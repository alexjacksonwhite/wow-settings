#!/bin/sh
# ./sync.sh
# Usage:
#   ./sync.sh pull {win|deck|mac}
#   ./sync.sh push {win|deck|mac}
#   ./sync.sh push win --addons-only --flavor=_forever_   # one flavor folder only
#   ./sync.sh {pull|push} {win|deck|mac} --dry    # list what differs, copy nothing
#   ./sync.sh pull win --dry --verbose            # also show what changed inside each differing SavedVariables file
#   ./sync.sh pull win --no-diff                  # copy every file whatever its size, mtime or data, never warn [NEWER]
#   ./sync.sh pull win --sv-only                  # SavedVariables only
#   ./sync.sh push win --addons-only              # AddOns only, replacing each folder whole
#   WIN_ROOT=/mnt/f/games/"World of Warcraft" ./sync.sh pull win --dry    # under WSL
#
# Syncs every client flavor folder (_retail_, _classic_beta_, ...) and, inside each,
# Interface/AddOns plus WTF/Account/<ACCOUNT>/SavedVariables for every account found.
# The local side is the directory containing this script; it runs from any cwd.
# Every file copied or removed is listed with its absolute path as [PULLED], [PUSHED] or [REMOVED].
#
# Behavior:
# - pull win:   pulls SavedVariables + AddOns from Windows -> local
# - pull deck:  pulls SavedVariables + AddOns from Steam Deck -> local
# - push win:   pushes SavedVariables ONLY from local -> Windows (AddOns only with --addons-only)
# - push deck:  pushes SavedVariables + AddOns from local -> Steam Deck
# - pull mac:   pulls SavedVariables + AddOns from the MacBook -> local
# - push mac:   pushes SavedVariables + AddOns from local -> MacBook
# - pull win:   also pulls, for every flavor, macros-*.txt (account-wide and per character) and each character's AddOns.txt
#   (the addon load list). --addons-only skips them.
# - pull (any platform) also pulls every per-character SavedVariables folder (WTF/Account/<ACCOUNT>/<realm>/<character>/SavedVariables).
#   Macros and AddOns.txt are never pulled from deck or mac.
# - push also pushes every per-character SavedVariables folder that has files, but never macros (the server keeps them).
# - push deck and push mac also push each character's AddOns.txt, creating the realm and character folders when missing.
#   push win never pushes AddOns.txt. A destination AddOns.txt that is newer is kept as [NEWER].
#
# Addon folders deleted on the source are removed from the destination: pull win deletes them locally (so git sees
# the deletion) and every push deletes them on the target. Blizzard_* folders are never removed, and nothing is
# pruned when the source has no addon folders at all. --dry lists them as "Only in".
#
# Blizzard_* addon folders are never copied to mac and never pushed to win, and in those directions each
# addon folder is replaced whole, so files an addon update removed do not linger.
#
# push never creates a flavor folder (the flavor must be installed). Under an installed flavor it creates the account, realm
# and character folders it needs, reusing an existing folder whose name differs only in case. It refuses to run when two
# local folders differing only in case would land in one destination folder.
#
# Nothing is deleted from SavedVariables or macros, in either direction. Every file a pull or push replaces is first moved to
# .scratch/backups/<time>-<platform>-<pid>/<flavor>/WTF/Account/..., same layout as the game; restore by copying it back.
# A failed backup aborts that folder's copy. AddOns are not backed up; they live in git.
# push never overwrites a SavedVariables file that is newer on the destination: it is listed as [NEWER] and kept, so pull
# from that machine first. A file with the same mtime but different content is replaced (after backup).
# pull lists a local file newer than its source as [NEWER], then replaces it after backing it up.
# Nothing checks whether WoW is running. WoW rewrites SavedVariables on logout and would undo a push, so quit it on the target.
# After a push, the destination is compared with the source and the script exits 6 if anything differs, except the [NEWER]
# files it kept on purpose. Files that exist only on the destination (e.g. Blizzard_*.lua the game writes) are not counted.
# *.bak files (the copy WoW makes of the previous SavedVariables on logout) are never synced in any direction.
# macros-*.old files are not pulled; *.old files inside SavedVariables are.
#
# Needs rsync. Files are compared by size and mtime (within 1s), and only what differs is copied. A SavedVariables .lua file
# that differs that way is then compared by data: WoW writes table keys in a different order on every save, so a file whose
# data is unchanged, ignoring key order inside a table and line endings, counts as unchanged and is not copied. List items
# keep their position, so a reordered list is a change. Anything the comparison cannot parse is compared line by line.
# Outside --dry, an unchanged file gets the source's mtime on the destination, so the next run skips the data comparison.
# sync-ignore.txt lists lines to leave out of that comparison: TAB, then a file name and an extended regex matched against
# "<table path><TAB><line>". A file whose only changes match a rule counts as unchanged, so those values move only when
# something else in the file changes.
# pull then rewrites each SavedVariables .lua file it copied with the keys of every table in a fixed order (numbers first,
# then text, list items stay put), so git diffs show only changed data. The mtime is kept, and a file is rewritten only when
# its data is identical before and after; an unparseable file is left as the game wrote it. Push sends the sorted file.
# Addon folders sync in parallel and flavors run concurrently. Under WSL, drives under /mnt are listed through
# powershell.exe to pick the addon folders that changed (stat over 9p is the bottleneck). Elsewhere find lists them
# with GNU -printf or BSD stat -f (macOS); with no fast lister, every addon folder is compared with rsync instead.
# git does not keep mtimes, so the first pull or push after a fresh checkout copies everything that git rewrote.
# After a push, the verify pass is skipped when nothing was copied and says so.
# POSIX sh: runs under dash, busybox, and bash.

set -eu
START_TIME="$(date +%s)"

MODE="${1:-}"
PLATFORM="${2:-}"
USAGE="Usage: $0 {pull|push} {win|deck|mac} [--dry [--verbose]] [--no-diff] [--sv-only|--addons-only] [--flavor=_name_]"

case "$MODE/$PLATFORM" in
  pull/win | pull/deck | pull/mac | push/win | push/deck | push/mac) ;;
  *)
    echo "$USAGE"
    exit 2
    ;;
esac

if [ "$#" -ge 2 ]; then shift 2; else set --; fi

DRY=0
VERBOSE=0
NO_DIFF=0
SCOPE=""
FLAVOR=""
for arg in "$@"; do
  case "$arg" in
    --dry) DRY=1 ;;
    --verbose) VERBOSE=1 ;;
    --no-diff) NO_DIFF=1 ;;
    --flavor=_*_) FLAVOR="${arg#--flavor=}" ;;
    --sv-only | --addons-only)
      if [ -n "$SCOPE" ] && [ "$SCOPE" != "$arg" ]; then
        echo "$USAGE"
        exit 2
      fi
      SCOPE="$arg"
      ;;
    *)
      echo "$USAGE"
      exit 2
      ;;
  esac
done

if [ "$VERBOSE" = 1 ] && [ "$DRY" = 0 ]; then
  echo "$USAGE"
  exit 2
fi

if [ "$NO_DIFF" = 1 ] && [ "$MODE" != pull ]; then
  echo "$USAGE"
  exit 2
fi
FORCE_OPT=""
[ "$NO_DIFF" = 0 ] || FORCE_OPT="--ignore-times"

WITH_SV=1
[ "$SCOPE" = "--addons-only" ] && WITH_SV=0

# push win never carries AddOns unless --addons-only asks for them explicitly.
WITH_ADDONS=1
[ "$SCOPE" = "--sv-only" ] && WITH_ADDONS=0
if [ "$MODE/$PLATFORM" = "push/win" ] && [ "$SCOPE" != "--addons-only" ]; then
  WITH_ADDONS=0
fi

REPLACE_ADDONS=0
case "$MODE/$PLATFORM" in
  push/win | pull/mac | push/mac) REPLACE_ADDONS=1 ;;
esac

# Addon folders deleted on the source are removed from the destination: pull win (the authoritative install) and every push.
PRUNE_ADDONS=0
case "$MODE/$PLATFORM" in
  pull/win | push/*) PRUNE_ADDONS=1 ;;
esac

# ----------------------------
# Layout (mirrors the game directory)
# ----------------------------
ADDONS_SUBPATH="Interface/AddOns"
ACCOUNTS_SUBPATH="WTF/Account"
SV_DIRNAME="SavedVariables"

# ----------------------------
# Install roots (the folders that hold the _flavor_ directories)
# ----------------------------
LOCAL_ROOT="$(cd "$(dirname "$0")" && pwd)"
WIN_ROOT="${WIN_ROOT:-/f/games/World of Warcraft}"
DECK_ROOT="/home/deck/Games/World of Warcraft"
MAC_ROOT="/Applications/World of Warcraft"
BLIZZARD_ADDON_GLOB="Blizzard_*"
TAB="$(printf '\t')"
NL="$(printf '\n.')"
NL="${NL%.}"
MTIME_WINDOW=1
GITKEEP=".gitkeep"
BAK_PATTERN="*.bak"
MACROS_PATTERN="macros-*.txt"
ADDONS_FILE="AddOns.txt"
# shellcheck disable=SC2016
PS_MANIFEST='Get-ChildItem -LiteralPath $r -Recurse -File -Force | ForEach-Object { "{0}|{1}|{2}" -f $_.FullName.Substring($r.Length+1).Replace("\","/"), $_.Length, ([DateTimeOffset]$_.LastWriteTimeUtc).ToUnixTimeSeconds() }'
# shellcheck disable=SC2016
SV_CANON_AWK='
BEGIN { ign = ENVIRON["SV_IGNORE"] }
function emit(path, text) { if (ign != "" && (path "\t" text) ~ ign) return; printf "%s\t%s\n", path, text }
{ sub(/\r$/, ""); sub(/^[ \t]+/, "") }
/^[{]$/ { n = ++cnt[depth]; depth++; if (depth > maxdepth) { bad = 1; exit } P[depth] = P[depth - 1] "/#" n; cnt[depth] = 0; emit(P[depth], $0); next }
/ = [{]$/ && /^([[]|[A-Za-z_])/ { depth++; if (depth > maxdepth) { bad = 1; exit } P[depth] = P[depth - 1] "/" substr($0, 1, length($0) - 4); cnt[depth] = 0; emit(P[depth], $0); next }
/^[}],?( +-- .*)?$/ { emit(P[depth], $0); depth--; if (depth < 0) { bad = 1; depth = 0 } next }
/^([[].+[]]|[A-Za-z_][A-Za-z0-9_]*) = / { emit(P[depth], $0); next }
{ emit(P[depth] "/@" ++pos[P[depth]], $0) }
END { if (depth != 0 || bad) print "UNBALANCED" }
'
# shellcheck disable=SC2016
SV_SORT_AWK='
BEGIN { depth = 0 }
function keytok(t,    i, n, c, k) {
  if (substr(t, 1, 2) == "[\"") {
    i = 3; n = length(t)
    while (i <= n) { c = substr(t, i, 1); if (c == "\\") { i += 2; continue } if (c == "\"") break; i++ }
    return "1S" clean(substr(t, 3, i - 3))
  }
  if (substr(t, 1, 1) == "[") {
    k = substr(t, 2, index(t, "]") - 2)
    if (k ~ /^-?[0-9]+([.][0-9]+)?$/) return "1N" sprintf("%032.10f", k + 1e15)
    return "1B" clean(k)
  }
  match(t, /^[A-Za-z_][A-Za-z0-9_]*/)
  return "1S" substr(t, 1, RLENGTH)
}
function clean(s) { gsub("\001", "\004", s); gsub("\002", "\004", s); gsub("\003", "\004", s); return s }
function pos() { return "0" sprintf("%09d", ++pc[depth]) }
function out(key) { printf "%s\001%s\n", key, $0 }
{ t = $0; sub(/\r$/, "", t); sub(/^[ \t]+/, "", t) }
t ~ /^[{]$/ { k = K[depth] "\002" pos(); depth++; K[depth] = k; pc[depth] = 0; out(k); next }
t ~ / = [{]$/ && t ~ /^([[]|[A-Za-z_])/ { k = K[depth] "\002" (depth == 0 ? pos() : keytok(t)); depth++; K[depth] = k; pc[depth] = 0; out(k); next }
t ~ /^[}],?( +-- .*)?$/ { out(K[depth] "\003"); depth--; next }
t ~ /^([[].+[]]|[A-Za-z_][A-Za-z0-9_]*) = / { out(K[depth] "\002" (depth == 0 ? pos() : keytok(t))); next }
{ out(K[depth] "\002" pos()) }
'
SV_SORT_STRIP='{ print substr($0, index($0, "\001") + 1) }'
RI_EQUIV=""
VERBOSE_LINES=20
VERBOSE_WIDTH=160
SV_MAX_DEPTH=100
IGNORE_FILE="$LOCAL_ROOT/sync-ignore.txt"

EXIT_NO_INSTALL=3
EXIT_NOTHING_SYNCED=4
EXIT_VERIFY_FAILED=6

BACKUP_ROOT="$LOCAL_ROOT/.scratch/backups"
BACKUP_DIR="$BACKUP_ROOT/$(date +%Y%m%d-%H%M%S)-$PLATFORM-$$"

# sv_ignore_rules NAME: prints one extended regex joining the sync-ignore.txt rules for the SavedVariables file NAME.
sv_ignore_rules() {
  [ -f "$IGNORE_FILE" ] || return 0
  awk -F "$TAB" -v name="$1" '$1 == name && $2 != "" { printf "%s(%s)", sep, $2; sep = "|" }' "$IGNORE_FILE"
}

# sv_canon FILE [strict]: prints the canonical form of a SavedVariables file: each line tagged with the path of its enclosing
# table, sorted, minus lines matching a sync-ignore.txt rule (all lines kept when strict). List items keep their position.
sv_canon() {
  if [ "${2:-}" = strict ]; then SV_IGNORE=""; else SV_IGNORE="$(sv_ignore_rules "${1##*/}")"; fi
  export SV_IGNORE
  LC_ALL=C awk -v maxdepth="$SV_MAX_DEPTH" "$SV_CANON_AWK" "$1" | LC_ALL=C sort
}

# sv_equivalent A B: succeeds when two SavedVariables files hold the same data, ignoring the order of keys inside a table
# and any line matching a sync-ignore.txt rule.
sv_equivalent() {
  se_a="$(mktemp)"
  se_b="$(mktemp)"
  sv_canon "$1" >"$se_a"
  sv_canon "$2" >"$se_b"
  se_rc=0
  cmp -s "$se_a" "$se_b" || se_rc=1
  rm -f "$se_a" "$se_b"
  return "$se_rc"
}

# sv_sort_file FILE: rewrites a pulled SavedVariables file with the keys of every table in a fixed order, so git diffs show
# only changed data. List items keep their position and the mtime is kept. The file is left alone unless its canonical
# form is identical before and after.
sv_sort_file() {
  ss_new="$(mktemp)"
  ss_old_canon="$(mktemp)"
  ss_new_canon="$(mktemp)"
  sv_canon "$1" strict >"$ss_old_canon"
  if grep -qx UNBALANCED "$ss_old_canon"; then
    echo "  [WARN] left unsorted, not parseable: $1"
  else
    LC_ALL=C awk "$SV_SORT_AWK" "$1" | LC_ALL=C sort | LC_ALL=C awk "$SV_SORT_STRIP" >"$ss_new"
    sv_canon "$ss_new" strict >"$ss_new_canon"
    if ! cmp -s "$ss_old_canon" "$ss_new_canon"; then
      echo "  [WARN] left unsorted, data check failed: $1"
    elif ! cmp -s "$1" "$ss_new"; then
      touch -r "$1" "$ss_new" && cat "$ss_new" >"$1" && touch -r "$ss_new" "$1"
    fi
  fi
  rm -f "$ss_new" "$ss_old_canon" "$ss_new_canon"
}

# sv_show_diff SRC DST: for a SavedVariables .lua file, prints the canonical lines only in SRC (+) and only in DST (-).
sv_show_diff() {
  case "$2" in */"$SV_DIRNAME"/*.lua) ;; *) return 0 ;; esac
  vd_src="$(mktemp)"
  vd_dst="$(mktemp)"
  sv_canon "$1" >"$vd_src"
  sv_canon "$2" >"$vd_dst"
  vd_add="$(LC_ALL=C comm -23 "$vd_src" "$vd_dst")"
  vd_del="$(LC_ALL=C comm -13 "$vd_src" "$vd_dst")"
  rm -f "$vd_src" "$vd_dst"
  vd_nadd=0
  vd_ndel=0
  [ -z "$vd_add" ] || vd_nadd="$(printf '%s\n' "$vd_add" | wc -l)"
  [ -z "$vd_del" ] || vd_ndel="$(printf '%s\n' "$vd_del" | wc -l)"
  echo "    +$((vd_nadd)) only in source, -$((vd_ndel)) only in destination"
  [ -z "$vd_add" ] || printf '%s\n' "$vd_add" | head -n "$VERBOSE_LINES" | cut -c1-"$VERBOSE_WIDTH" | sed 's/^/    + /'
  [ -z "$vd_del" ] || printf '%s\n' "$vd_del" | head -n "$VERBOSE_LINES" | cut -c1-"$VERBOSE_WIDTH" | sed 's/^/    - /'
  [ "$vd_nadd" -le "$VERBOSE_LINES" ] && [ "$vd_ndel" -le "$VERBOSE_LINES" ] || echo "    (first $VERBOSE_LINES per side shown)"
}

# itemize_path LINE: sets ri_path to the file name in an rsync -i line (rsync 3 pads the code to 11 chars, openrsync to 9).
itemize_path() {
  case "$1" in
    '*deleting'*) ip_rest="${1#*deleting}"; ri_path="${ip_rest#"${ip_rest%%[! ]*}"}" ;;
    *) ri_path="${1#* }" ;;
  esac
}

# rsync_items SRC DST [rsync opts]: dry-run compare by size and mtime; prints "new|differ|gone<TAB>relative path" per file.
rsync_items() {
  ri_src="$1"
  ri_dst="$2"
  shift 2
  ri_out="$(rsync -rni -t --modify-window="$MTIME_WINDOW" ${FORCE_OPT:+"$FORCE_OPT"} --exclude="$GITKEEP" --exclude="$BAK_PATTERN" "$@" "$ri_src"/ "$ri_dst"/)" || return 1
  [ -n "$ri_out" ] || return 0
  printf '%s\n' "$ri_out" | while IFS= read -r ri_line; do
    itemize_path "$ri_line"
    case "$ri_line" in
      '>f+++++++'*) printf 'new\t%s\n' "$ri_path" ;;
      '>f'*)
        case "$ri_dst/$ri_path" in
          */"$SV_DIRNAME"/*.lua)
            if [ "$NO_DIFF" = 0 ] && sv_equivalent "$ri_src/$ri_path" "$ri_dst/$ri_path"; then
              [ -z "$RI_EQUIV" ] || printf '/%s\n' "$ri_path" | sed 's/[][*?\\]/\\&/g' >>"$RI_EQUIV"
              [ "$DRY" = 1 ] || touch -r "$ri_src/$ri_path" "$ri_dst/$ri_path" 2>/dev/null || true
              continue
            fi
            ;;
        esac
        printf 'differ\t%s\n' "$ri_path"
        ;;
      '*deleting'*) printf 'gone\t%s\n' "$ri_path" ;;
    esac
  done
}

# report_items SRC DST ITEMS: lists files that differ or exist on only one side.
report_items() {
  printf '%s\n' "$3" | while IFS="$TAB" read -r ri_tag ri_path; do
    case "$ri_tag" in
      new) echo "  Only in $1: $ri_path" ;;
      differ)
        echo "  Files differ: $2/$ri_path"
        [ "$VERBOSE" = 0 ] || sv_show_diff "$1/$ri_path" "$2/$ri_path"
        ;;
      gone) echo "  Only in $2: $ri_path" ;;
    esac
  done
}

# warn_newer SRC DST ITEMS [rsync opts]: lists DST files that differ from SRC and are newer, which a copy would overwrite.
warn_newer() {
  wn_src="$1"
  wn_dst="$2"
  wn_items="$3"
  shift 3
  wn_kept="$(mktemp)"
  rsync_items "$wn_src" "$wn_dst" --update "$@" >"$wn_kept" || return 1
  printf '%s\n' "$wn_items" | grep -vxFf "$wn_kept" | while IFS="$TAB" read -r wn_tag wn_path; do
    [ "$wn_tag" = differ ] && echo "  [NEWER] $wn_dst/$wn_path"
  done || true
  rm -f "$wn_kept"
}

# sync_dir SRC DST WARN [rsync opts]: one compare pass, then copies only if something differs; never a .gitkeep.
# Extra opts such as --delete go to rsync.
sync_dir() {
  sd_src="$1"
  sd_dst="$2"
  sd_warn="$3"
  shift 3
  if [ ! -d "$sd_dst" ]; then
    if [ "$DRY" = 1 ]; then
      echo "  new directory: $sd_dst"
      return 0
    fi
    mkdir -p "$sd_dst" || return 1
  fi
  sd_eq="$(mktemp)"
  RI_EQUIV="$sd_eq"
  sd_items="$(rsync_items "$sd_src" "$sd_dst" "$@")" || {
    RI_EQUIV=""
    rm -f "$sd_eq"
    return 1
  }
  RI_EQUIV=""
  if [ -z "$sd_items" ]; then
    rm -f "$sd_eq"
    return 0
  fi
  [ "$sd_warn" = 0 ] || [ "$NO_DIFF" = 1 ] || warn_newer "$sd_src" "$sd_dst" "$sd_items" "$@"
  if [ "$DRY" = 1 ]; then
    report_items "$sd_src" "$sd_dst" "$sd_items"
    rm -f "$sd_eq"
    return 0
  fi
  echo changed >>"$CHANGE_MARK"
  sd_rc=0
  sd_out="$(rsync -rti --modify-window="$MTIME_WINDOW" ${FORCE_OPT:+"$FORCE_OPT"} --exclude="$GITKEEP" --exclude="$BAK_PATTERN" "--exclude-from=$sd_eq" "$@" "$sd_src"/ "$sd_dst"/)" || sd_rc=$?
  rm -f "$sd_eq"
  if [ "$MODE" = pull ]; then sd_label=PULLED; else sd_label=PUSHED; fi
  printf '%s\n' "$sd_out" | while IFS= read -r sd_line; do
    case "$sd_line" in
      '>f'*)
        itemize_path "$sd_line"
        echo "  [$sd_label] $sd_dst/$ri_path"
        if [ "$MODE" = pull ]; then
          case "$sd_dst/$ri_path" in
            */"$SV_DIRNAME"/*.lua) sv_sort_file "$sd_dst/$ri_path" ;;
          esac
        fi
        ;;
      '*deleting'*) itemize_path "$sd_line"; echo "  [REMOVED] $sd_dst/$ri_path" ;;
    esac
  done
  return "$sd_rc"
}

# manifest DIR: prints "relative path|size|epoch seconds" per file; fails when no fast lister exists here.
# Drives under /mnt are listed by Windows itself, which is far faster than stat over 9p.
manifest() {
  [ -d "$1" ] || return 0
  case "$1" in
    /mnt/?/*)
      command -v powershell.exe >/dev/null 2>&1 || return 1
      command -v wslpath >/dev/null 2>&1 || return 1
      mf_win="$(wslpath -w "$1")" || return 1
      mf_raw="$(mktemp)"
      powershell.exe -NoProfile -NonInteractive -Command "\$r='$mf_win'; $PS_MANIFEST" >"$mf_raw" || return 1
      tr -d '\r' <"$mf_raw"
      rm -f "$mf_raw"
      ;;
    *)
      if [ -n "$(find . -maxdepth 0 -printf x 2>/dev/null)" ]; then
        (cd "$1" && find . -type f -printf '%P|%s|%Ts\n')
      elif stat -f '%m' . >/dev/null 2>&1; then
        (cd "$1" && find . -type f -exec stat -f '%N|%z|%m' {} + | sed 's|^\./||')
      else
        return 1
      fi
      ;;
  esac
}

# changed_addons SRC DST: prints the addon folders whose files differ in name, size or mtime. Fails when no manifest is available.
changed_addons() {
  cha_tmp="$(mktemp -d)"
  manifest "$1" >"$cha_tmp/src" &
  cha_src_pid=$!
  manifest "$2" >"$cha_tmp/dst" &
  cha_dst_pid=$!
  cha_ok=0
  wait "$cha_src_pid" || cha_ok=1
  wait "$cha_dst_pid" || cha_ok=1
  if [ "$cha_ok" = 1 ]; then
    rm -rf "$cha_tmp"
    return 1
  fi
  awk -F'|' -v replace="$REPLACE_ADDONS" -v window="$MTIME_WINDOW" '
    function comp(p) { return substr(p, 1, index(p, "/") - 1) }
    function skip(p) { return index(p, "/") == 0 || p ~ /(^|\/)\.gitkeep$/ }
    FILENAME == ARGV[1] { if (!skip($1)) { size[$1] = $2; mtime[$1] = $3 } ; next }
    {
      if (skip($1)) next
      seen[$1] = 1
      if (!($1 in size)) { if (replace) bad[comp($1)] = 1 }
      else if (size[$1] + 0 != $2 + 0 || mtime[$1] - $3 > window || $3 - mtime[$1] > window) bad[comp($1)] = 1
    }
    END {
      for (k in size) if (!(k in seen)) bad[comp(k)] = 1
      for (a in bad) print a
    }' "$cha_tmp/src" "$cha_tmp/dst" | sort
  rm -rf "$cha_tmp"
}

# prune_addons SRC DST: removes addon folders from DST that SRC no longer has; Blizzard's own are kept. Skipped when SRC has none.
prune_addons() {
  pa_found=0
  for pa_dir in "$1"/*/; do
    [ -d "$pa_dir" ] && pa_found=1
  done
  if [ "$pa_found" = 0 ]; then
    echo "[WARN] no addon folders in $1, not pruning $2"
    return 0
  fi
  for pa_dir in "$2"/*/; do
    [ -d "$pa_dir" ] || continue
    pa_name="$(basename "$pa_dir")"
    # shellcheck disable=SC2254
    case "$pa_name" in
      $BLIZZARD_ADDON_GLOB) continue ;;
    esac
    [ ! -d "$1/$pa_name" ] || continue
    if [ "$DRY" = 1 ]; then
      echo "  Only in $2: $pa_name"
    else
      echo "[REMOVE] $2/$pa_name"
      rm -rf "${2:?}/$pa_name"
      echo changed >>"$CHANGE_MARK"
    fi
  done
}

# copy_addons SRC DST: syncs addon folders in parallel. Replace mode makes each folder match whole and skips Blizzard's own.
copy_addons() {
  ca_tmp="$(mktemp -d)"
  [ "$DRY" = 1 ] || mkdir -p "$2"
  if [ "$NO_DIFF" = 1 ] || ! changed_addons "$1" "$2" >"$ca_tmp/names"; then
    for ca_addon in "$1"/*/; do
      [ -d "$ca_addon" ] && basename "$ca_addon"
    done >"$ca_tmp/names"
  fi
  ca_n=0
  if [ "$REPLACE_ADDONS" = 0 ]; then
    { sync_dir "$1" "$2" 1 --exclude='/*/' >"$ca_tmp/$ca_n.out" 2>&1 || : >"$ca_tmp/$ca_n.fail"; } &
    ca_n=$((ca_n + 1))
  fi
  while IFS= read -r ca_name; do
    [ -d "$1/$ca_name" ] || continue
    if [ "$REPLACE_ADDONS" = 1 ]; then
      # shellcheck disable=SC2254
      case "$ca_name" in
        $BLIZZARD_ADDON_GLOB) continue ;;
      esac
      { sync_dir "$1/$ca_name" "$2/$ca_name" 0 --delete >"$ca_tmp/$ca_n.out" 2>&1 || : >"$ca_tmp/$ca_n.fail"; } &
    else
      { sync_dir "$1/$ca_name" "$2/$ca_name" 1 >"$ca_tmp/$ca_n.out" 2>&1 || : >"$ca_tmp/$ca_n.fail"; } &
    fi
    ca_n=$((ca_n + 1))
  done <"$ca_tmp/names"
  wait
  ca_i=0
  while [ "$ca_i" -lt "$ca_n" ]; do
    cat "$ca_tmp/$ca_i.out"
    ca_i=$((ca_i + 1))
  done
  ca_failed=0
  for ca_f in "$ca_tmp"/*.fail; do
    [ -e "$ca_f" ] && ca_failed=1
  done
  rm -rf "$ca_tmp"
  if [ "$ca_failed" = 1 ]; then
    echo "[ERROR] rsync failed for an addon folder under $1"
    exit 1
  fi
  [ "$PRUNE_ADDONS" = 0 ] || prune_addons "$1" "$2"
}

# push_keep_newer SRC DST [rsync opts]: like sync_dir, but a destination file newer than the source is never overwritten;
# it is listed as [NEWER] and kept. Pull it first, then push. A file with the same mtime is treated as stale and replaced.
push_keep_newer() {
  pk_src="$1"
  pk_dst="$2"
  shift 2
  pk_skip="$(mktemp)"
  if [ -d "$pk_dst" ]; then
    pk_items="$(rsync_items "$pk_src" "$pk_dst" "$@")" || {
      rm -f "$pk_skip"
      return 1
    }
    printf '%s\n' "$pk_items" | while IFS="$TAB" read -r pk_tag pk_path; do
      if [ "$pk_tag" = differ ] && [ "$pk_dst/$pk_path" -nt "$pk_src/$pk_path" ]; then
        echo "  [NEWER] $pk_dst/$pk_path (kept)"
        printf '/%s\n' "$pk_path" | sed 's/[][*?\\]/\\&/g' >>"$pk_skip"
      fi
    done
  fi
  pk_rc=0
  sync_dir "$pk_src" "$pk_dst" 0 "--exclude-from=$pk_skip" "$@" || pk_rc=$?
  rm -f "$pk_skip"
  return "$pk_rc"
}

# match_dir PARENT NAME: prints the child of PARENT named NAME, or the one differing only in case, else NAME.
match_dir() {
  if [ -d "$1/$2" ]; then
    printf '%s\n' "$2"
    return 0
  fi
  md_want="$(printf '%s' "$2" | tr '[:upper:]' '[:lower:]')"
  for md_dir in "$1"/*/; do
    [ -d "$md_dir" ] || continue
    md_name="$(basename "$md_dir")"
    if [ "$(printf '%s' "$md_name" | tr '[:upper:]' '[:lower:]')" = "$md_want" ]; then
      printf '%s\n' "$md_name"
      return 0
    fi
  done
  printf '%s\n' "$2"
}

# push_character_sv SRC_ACCOUNT_DIR DST_ACCOUNT_DIR REL: pushes the SavedVariables (and AddOns.txt, except to win) of every local
# character folder that has any, creating the realm and character folders on the destination when missing. One rsync runs per
# realm; a character whose destination folder differs in case is pushed on its own. Refuses to run when two local folders that
# differ only in case would land in one destination folder.
push_character_sv() {
  pa_src="$1"
  pa_dst="$2"
  pa_all=""
  for pa_realm in "$pa_src"/*/; do
    [ -d "$pa_realm" ] || continue
    pa_realm_name="${pa_realm%/}"
    pa_realm_name="${pa_realm_name##*/}"
    if [ -d "$pa_dst/$pa_realm_name" ]; then pa_realm_dst="$pa_realm_name"; else pa_realm_dst="$(match_dir "$pa_dst" "$pa_realm_name")"; fi
    pa_filter="$(mktemp)"
    pa_apart="$(mktemp)"
    pa_rels=""
    for pa_char in "$pa_realm"*/; do
      pa_list=""
      if [ "$PLATFORM" != win ] && [ -f "$pa_char$ADDONS_FILE" ]; then pa_list="--include=$ADDONS_FILE"; fi
      if [ ! -d "$pa_char$SV_DIRNAME" ] && [ -z "$pa_list" ]; then continue; fi
      pa_char_name="${pa_char%/}"
      pa_char_name="${pa_char_name##*/}"
      if [ -d "$pa_dst/$pa_realm_dst/$pa_char_name" ]; then pa_char_dst="$pa_char_name"; else pa_char_dst="$(match_dir "$pa_dst/$pa_realm_dst" "$pa_char_name")"; fi
      pa_rels="$pa_rels$pa_realm_dst/$pa_char_dst$NL"
      if [ "$pa_char_dst" = "$pa_char_name" ]; then
        case "$pa_char_name" in
          *[][*?\\]*) pa_esc="$(printf '%s' "$pa_char_name" | sed 's/[][*?\\]/\\&/g')" ;;
          *) pa_esc="$pa_char_name" ;;
        esac
        printf '/%s/\n' "$pa_esc" >>"$pa_filter"
        if [ -d "$pa_char$SV_DIRNAME" ]; then printf '/%s/%s/\n/%s/%s/**\n' "$pa_esc" "$SV_DIRNAME" "$pa_esc" "$SV_DIRNAME" >>"$pa_filter"; fi
        if [ -n "$pa_list" ]; then printf '/%s/%s\n' "$pa_esc" "$ADDONS_FILE" >>"$pa_filter"; fi
      else
        printf '%s\t%s\t%s\n' "$pa_char" "$pa_realm_dst/$pa_char_dst" "$pa_list" >>"$pa_apart"
      fi
    done
    pa_all="$pa_all$pa_rels"
    pa_dup="$(printf '%s' "$pa_all" | tr '[:upper:]' '[:lower:]' | sort | uniq -d | sed -n 1p)"
    if [ -n "$pa_dup" ]; then
      echo "[ERROR] $3/$pa_dup: two local folders differ only in case and map to one destination folder"
      rm -f "$pa_filter" "$pa_apart"
      return 1
    fi
    while IFS="$TAB" read -r pa_char pa_rel pa_list; do
      push_keep_newer "$pa_char" "$pa_dst/$pa_rel" --prune-empty-dirs --backup "--backup-dir=$BACKUP_DIR/$3/$pa_rel" \
        --include="$SV_DIRNAME/" --include="$SV_DIRNAME/**" ${pa_list:+"$pa_list"} --exclude='*' || { rm -f "$pa_filter" "$pa_apart"; return 1; }
    done <"$pa_apart"
    if [ -s "$pa_filter" ]; then
      push_keep_newer "$pa_realm" "$pa_dst/$pa_realm_dst" --prune-empty-dirs --backup "--backup-dir=$BACKUP_DIR/$3/$pa_realm_dst" \
        "--include-from=$pa_filter" --exclude='*' || { rm -f "$pa_filter" "$pa_apart"; return 1; }
    fi
    rm -f "$pa_filter" "$pa_apart"
  done
}

# sync_flavor SRC_ROOT DST_ROOT FLAVOR WITH_ADDONS REQUIRE_DST
# REQUIRE_DST=1 skips (with a warning) a flavor that is not installed on the destination; accounts and characters are created.
sync_flavor() {
  sf_src="$1/$3"
  sf_dst="$2/$3"

  if [ "$5" = 1 ] && [ ! -d "$sf_dst" ]; then
    echo "[SKIP] $3: not installed at $2"
    return 0
  fi

  if [ "$4" = 1 ] && [ -d "$sf_src/$ADDONS_SUBPATH" ]; then
    echo "[$TAG] $3/$ADDONS_SUBPATH"
    copy_addons "$sf_src/$ADDONS_SUBPATH" "$sf_dst/$ADDONS_SUBPATH"
    FLAVOR_COPIED=$((FLAVOR_COPIED + 1))
  fi

  [ "$WITH_SV" = 1 ] || return 0

  for sf_account_dir in "$sf_src/$ACCOUNTS_SUBPATH"/*/; do
    [ -d "$sf_account_dir" ] || continue
    sf_name="$(basename "$sf_account_dir")"
    [ "$sf_name" != "$SV_DIRNAME" ] || continue
    sf_account="$(match_dir "$sf_dst/$ACCOUNTS_SUBPATH" "$sf_name")"
    sf_acct_dst="$sf_dst/$ACCOUNTS_SUBPATH/$sf_account"
    sf_acct_rel="$3/$ACCOUNTS_SUBPATH/$sf_account"
    if [ -d "$sf_account_dir$SV_DIRNAME" ]; then
      echo "[$TAG] $sf_acct_rel/$SV_DIRNAME"
      if [ "$MODE" = push ]; then
        push_keep_newer "$sf_account_dir$SV_DIRNAME" "$sf_acct_dst/$SV_DIRNAME" \
          --backup "--backup-dir=$BACKUP_DIR/$sf_acct_rel/$SV_DIRNAME" || return 1
      else
        sync_dir "$sf_account_dir$SV_DIRNAME" "$sf_acct_dst/$SV_DIRNAME" 1 \
          --backup "--backup-dir=$BACKUP_DIR/$sf_acct_rel/$SV_DIRNAME" || return 1
      fi
    fi
    if [ "$MODE" = pull ]; then
      if [ "$PLATFORM" = win ]; then
        sf_macros="--include=$MACROS_PATTERN"
        sf_list="--include=*/*/$ADDONS_FILE"
        sf_what="macros + AddOns.txt + character"
      else
        sf_macros=""
        sf_list=""
        sf_what="character"
      fi
      echo "[$TAG] $sf_acct_rel ($sf_what $SV_DIRNAME)"
      sync_dir "$sf_account_dir" "$sf_acct_dst" 1 --prune-empty-dirs --backup "--backup-dir=$BACKUP_DIR/$sf_acct_rel" \
        --exclude="/$SV_DIRNAME/" --include='*/' ${sf_macros:+"$sf_macros"} ${sf_list:+"$sf_list"} --include="*/*/$SV_DIRNAME/**" --exclude='*' || return 1
    else
      echo "[$TAG] $sf_acct_rel (character $SV_DIRNAME)"
      push_character_sv "$sf_account_dir" "$sf_acct_dst" "$sf_acct_rel" || return 1
    fi
    FLAVOR_COPIED=$((FLAVOR_COPIED + 1))
  done
}

# sync_all SRC_ROOT DST_ROOT WITH_ADDONS REQUIRE_DST
# Flavors run concurrently; their output is replayed in order.
sync_all() {
  sa_tmp="$(mktemp -d)"
  sa_n=0
  for sa_flavor_dir in "$1"/_*_/; do
    [ -d "$sa_flavor_dir" ] || continue
    sa_flavor="$(basename "$sa_flavor_dir")"
    [ -z "$FLAVOR" ] || [ "$FLAVOR" = "$sa_flavor" ] || continue
    {
      FLAVOR_COPIED=0
      if sync_flavor "$1" "$2" "$sa_flavor" "$3" "$4" >"$sa_tmp/$sa_n.out" 2>&1; then
        echo "$FLAVOR_COPIED" >"$sa_tmp/$sa_n.count"
      else
        : >"$sa_tmp/$sa_n.fail"
      fi
    } &
    sa_n=$((sa_n + 1))
  done
  wait
  sa_i=0
  while [ "$sa_i" -lt "$sa_n" ]; do
    cat "$sa_tmp/$sa_i.out"
    [ ! -e "$sa_tmp/$sa_i.fail" ] || sa_failed=1
    [ ! -e "$sa_tmp/$sa_i.count" ] || COPIED=$((COPIED + $(cat "$sa_tmp/$sa_i.count")))
    sa_i=$((sa_i + 1))
  done
  rm -rf "$sa_tmp"
  [ "${sa_failed:-0}" = 0 ] || exit 1
}

case "$PLATFORM" in
  win) REMOTE_ROOT="$WIN_ROOT" ;;
  deck) REMOTE_ROOT="$DECK_ROOT" ;;
  mac) REMOTE_ROOT="$MAC_ROOT" ;;
esac

# Never create the install tree. A missing game install means the paths above
# are wrong; silently building F:\games\... and reporting [OK] hides it.
if [ ! -d "$REMOTE_ROOT" ]; then
  echo "[ERROR] No game install at: $REMOTE_ROOT"
  echo "        Check WIN_ROOT / DECK_ROOT / MAC_ROOT at the top of this script."
  exit "$EXIT_NO_INSTALL"
fi

COPIED=0
CHANGE_MARK="$(mktemp)"
trap 'rm -f "$CHANGE_MARK"' EXIT
if [ "$DRY" = 1 ]; then
  TAG="DRY"
else
  TAG="COPY"
fi

if [ "$WITH_SV" = 1 ] && [ "$WITH_ADDONS" = 1 ]; then
  WHAT="SavedVariables + AddOns"
elif [ "$WITH_SV" = 1 ]; then
  WHAT="SavedVariables ONLY"
else
  WHAT="AddOns ONLY"
fi

if [ "$MODE" = "pull" ]; then
  sync_all "$REMOTE_ROOT" "$LOCAL_ROOT" "$WITH_ADDONS" 0
  LABEL="$WHAT ($PLATFORM -> local)"
else
  sync_all "$LOCAL_ROOT" "$REMOTE_ROOT" "$WITH_ADDONS" 1
  LABEL="$WHAT (local -> $PLATFORM)"
fi

if [ "$COPIED" -eq 0 ]; then
  echo "[ERROR] Nothing was synced: no matching flavor or account folders found."
  exit "$EXIT_NOTHING_SYNCED"
fi

if [ "$MODE" = push ] && [ "$DRY" = 0 ]; then
  verify_log="$(mktemp)"
  DRY=1
  TAG=DRY
  [ ! -s "$CHANGE_MARK" ] || sync_all "$LOCAL_ROOT" "$REMOTE_ROOT" "$WITH_ADDONS" 1 >"$verify_log"
  DRY=0
  TAG=COPY
  verify_found="$(grep -E '^  (Files|Only in|new directory)' "$verify_log" | grep -v -F "  Only in $REMOTE_ROOT" || true)"
  rm -f "$verify_log"
  if [ -n "$verify_found" ]; then
    verify_diffs="$(printf '%s\n' "$verify_found" | wc -l | tr -d ' ')"
    printf '%s\n' "$verify_found"
  else
    verify_diffs=0
  fi
  if [ "$verify_diffs" -gt 0 ]; then
    echo "[ERROR] $verify_diffs difference(s) remain after push"
    exit "$EXIT_VERIFY_FAILED"
  fi
  if [ -s "$CHANGE_MARK" ]; then
    echo "[VERIFY] $PLATFORM matches local"
  else
    echo "[VERIFY] nothing needed copying"
  fi
fi

ELAPSED=$(($(date +%s) - START_TIME))
if [ "$DRY" = 1 ]; then
  echo "[OK] dry run $MODE: $COPIED checked, nothing copied, $LABEL (${ELAPSED}s)"
else
  echo "[OK] $MODE: $COPIED copied, $LABEL (${ELAPSED}s)"
fi
