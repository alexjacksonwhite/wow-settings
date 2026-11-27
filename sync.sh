#!/bin/sh
# ./sync.sh
# Usage:
#   ./sync.sh pull {win|deck|mac}
#   ./sync.sh push {win|deck|mac}
#   ./sync.sh push win --addons-only --flavor=_forever_   # one flavor folder only
#   ./sync.sh {pull|push} {win|deck|mac} --dry    # list what differs, copy nothing
#   ./sync.sh pull win --sv-only                  # SavedVariables only
#   ./sync.sh push win --addons-only              # AddOns only, replacing each folder whole
#   ./sync.sh push mac --force                    # push even while WoW is running
#   WIN_ROOT=/mnt/f/games/"World of Warcraft" ./sync.sh pull win --dry    # under WSL
#
# Syncs every client flavor folder (_retail_, _classic_beta_, ...) and, inside each,
# Interface/AddOns plus WTF/Account/<ACCOUNT>/SavedVariables for every account found.
# The local side is the directory containing this script; it runs from any cwd.
#
# Behavior:
# - pull win:   pulls SavedVariables + AddOns from Windows -> local
# - pull deck:  pulls SavedVariables + AddOns from Steam Deck -> local
# - push win:   pushes SavedVariables ONLY from local -> Windows (AddOns only with --addons-only)
# - push deck:  pushes SavedVariables + AddOns from local -> Steam Deck
# - pull mac:   pulls SavedVariables + AddOns from the MacBook -> local
# - push mac:   pushes SavedVariables + AddOns from local -> MacBook
# - pull (any platform) also pulls macros-*.txt (macros-cache.txt, macros-local.txt) for every flavor: account-wide
#   (WTF/Account/<ACCOUNT>/) and per character (WTF/Account/<ACCOUNT>/<realm>/<character>/). Push never sends macros;
#   --addons-only skips them.
#
# Addon folders deleted on the source are removed from the destination: pull win deletes them locally (so git sees
# the deletion) and every push deletes them on the target. Blizzard_* folders are never removed, and nothing is
# pruned when the source has no addon folders at all. --dry lists them as "Only in".
#
# Blizzard_* addon folders are never copied to mac and never pushed to win, and in those directions each
# addon folder is replaced whole, so files an addon update removed do not linger.
#
# push only writes into flavor and account folders that already exist on the target.
# Before a push overwrites SavedVariables, the destination copy goes to .scratch/backups/<time>-<platform>/
# (AddOns are not backed up; they live in git). To restore, copy a backup over its folder on the target.
# Any file that differs and is newer on the destination is listed as [NEWER] before a copy overwrites it.
# push mac refuses to run while WoW is open unless --force is given.
# After a push, the destination is compared with the source and the script exits 6 if anything differs.
# Files that exist only on the destination (e.g. Blizzard_*.lua the game writes into SavedVariables) are not counted.
# *.bak files (the copy WoW makes of the previous SavedVariables on logout) are never synced in any direction.
# Macro files are merged into local without deleting; *.old files are never pulled.
#
# Needs rsync. Files are compared by size and mtime (within 1s), not content, and only what differs is copied.
# Addon folders sync in parallel and flavors run concurrently. Under WSL, drives under /mnt are listed through
# powershell.exe to pick the addon folders that changed (stat over 9p is the bottleneck). Elsewhere find lists them
# with GNU -printf or BSD stat -f (macOS); with no fast lister, every addon folder is compared with rsync instead.
# git does not keep mtimes, so the first pull or push after a fresh checkout copies everything that git rewrote.
# After a push, the verify pass is skipped when nothing was copied.
# POSIX sh: runs under dash, busybox, and bash.

set -eu
START_TIME="$(date +%s)"

MODE="${1:-}"
PLATFORM="${2:-}"
USAGE="Usage: $0 {pull|push} {win|deck|mac} [--dry] [--force] [--sv-only|--addons-only] [--flavor=_name_]"

case "$MODE/$PLATFORM" in
  pull/win | pull/deck | pull/mac | push/win | push/deck | push/mac) ;;
  *)
    echo "$USAGE"
    exit 2
    ;;
esac

if [ "$#" -ge 2 ]; then shift 2; else set --; fi

DRY=0
FORCE=0
SCOPE=""
FLAVOR=""
for arg in "$@"; do
  case "$arg" in
    --dry) DRY=1 ;;
    --flavor=_*_) FLAVOR="${arg#--flavor=}" ;;
    --force) FORCE=1 ;;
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
MTIME_WINDOW=1
GITKEEP=".gitkeep"
BAK_PATTERN="*.bak"
MACROS_PATTERN="macros-*.txt"
# shellcheck disable=SC2016
PS_MANIFEST='Get-ChildItem -LiteralPath $r -Recurse -File -Force | ForEach-Object { "{0}|{1}|{2}" -f $_.FullName.Substring($r.Length+1).Replace("\","/"), $_.Length, ([DateTimeOffset]$_.LastWriteTimeUtc).ToUnixTimeSeconds() }'

EXIT_NO_INSTALL=3
EXIT_NOTHING_SYNCED=4
EXIT_GAME_RUNNING=5
EXIT_VERIFY_FAILED=6

WOW_PROCESS_PATTERN="World of Warcraft.app/Contents/MacOS/World of Warcraft"
BACKUP_ROOT="$LOCAL_ROOT/.scratch/backups"
BACKUP_DIR="$BACKUP_ROOT/$(date +%Y%m%d-%H%M%S)-$PLATFORM"

# rsync_items SRC DST [rsync opts]: dry-run compare by size and mtime; prints "new|differ|gone<TAB>relative path" per file.
rsync_items() {
  ri_src="$1"
  ri_dst="$2"
  shift 2
  ri_out="$(rsync -rni -t --modify-window="$MTIME_WINDOW" --exclude="$GITKEEP" --exclude="$BAK_PATTERN" "$@" "$ri_src"/ "$ri_dst"/)" || return 1
  [ -n "$ri_out" ] || return 0
  printf '%s\n' "$ri_out" | while IFS= read -r ri_line; do
    ri_path="${ri_line#????????????}"
    case "$ri_line" in
      '>f+++++++++'*) printf 'new\t%s\n' "$ri_path" ;;
      '>f'*) printf 'differ\t%s\n' "$ri_path" ;;
      '*deleting'*) printf 'gone\t%s\n' "$ri_path" ;;
    esac
  done
}

# report_items SRC DST ITEMS: lists files that differ or exist on only one side.
report_items() {
  printf '%s\n' "$3" | while IFS="$TAB" read -r ri_tag ri_path; do
    case "$ri_tag" in
      new) echo "  Only in $1: $ri_path" ;;
      differ) echo "  Files differ: $2/$ri_path" ;;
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

# backup_sv SRC REL: saves the destination SavedVariables folder SRC under BACKUP_DIR/REL before a push overwrites it.
backup_sv() {
  [ -d "$1" ] || return 0
  mkdir -p "$BACKUP_DIR/$2"
  cp -Rp "$1"/. "$BACKUP_DIR/$2"/
  BACKED_UP=$((BACKED_UP + 1))
  echo "[BACKUP] $2 -> $BACKUP_DIR/$2"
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
  sd_items="$(rsync_items "$sd_src" "$sd_dst" "$@")" || return 1
  [ -n "$sd_items" ] || return 0
  [ "$sd_warn" = 0 ] || warn_newer "$sd_src" "$sd_dst" "$sd_items" "$@"
  if [ "$DRY" = 1 ]; then
    report_items "$sd_src" "$sd_dst" "$sd_items"
    return 0
  fi
  echo changed >>"$CHANGE_MARK"
  rsync -rt --modify-window="$MTIME_WINDOW" --exclude="$GITKEEP" --exclude="$BAK_PATTERN" "$@" "$sd_src"/ "$sd_dst"/
}

# copy_dir_contents SRC DST: merges SRC into DST, keeping files that exist only on DST.
copy_dir_contents() {
  sync_dir "$1" "$2" 1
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
  if ! changed_addons "$1" "$2" >"$ca_tmp/names"; then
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

# sync_flavor SRC_ROOT DST_ROOT FLAVOR WITH_ADDONS REQUIRE_DST
# REQUIRE_DST=1 skips (with a warning) anything missing on the destination instead of creating it.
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
    [ -d "$sf_account_dir$SV_DIRNAME" ] || continue
    sf_account="$(basename "$sf_account_dir")"
    if [ "$5" = 1 ] && [ ! -d "$sf_dst/$ACCOUNTS_SUBPATH/$sf_account" ]; then
      echo "[SKIP] $3/$ACCOUNTS_SUBPATH/$sf_account: account not found at $2"
      continue
    fi
    echo "[$TAG] $3/$ACCOUNTS_SUBPATH/$sf_account/$SV_DIRNAME"
    if [ "$MODE" = push ] && [ "$DRY" = 0 ]; then
      backup_sv "$sf_dst/$ACCOUNTS_SUBPATH/$sf_account/$SV_DIRNAME" "$3/$ACCOUNTS_SUBPATH/$sf_account/$SV_DIRNAME"
    fi
    copy_dir_contents "$sf_account_dir$SV_DIRNAME" "$sf_dst/$ACCOUNTS_SUBPATH/$sf_account/$SV_DIRNAME"
    FLAVOR_COPIED=$((FLAVOR_COPIED + 1))
    if [ "$MODE" = pull ]; then
      echo "[$TAG] $3/$ACCOUNTS_SUBPATH/$sf_account (macros)"
      sync_dir "$sf_account_dir" "$sf_dst/$ACCOUNTS_SUBPATH/$sf_account" 1 \
        --prune-empty-dirs --exclude="$SV_DIRNAME/" --include='*/' --include="$MACROS_PATTERN" --exclude='*'
    fi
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

if [ "$MODE/$PLATFORM" = push/mac ] && [ "$DRY" = 0 ] && [ "$FORCE" = 0 ] && pgrep -f "$WOW_PROCESS_PATTERN" >/dev/null; then
  echo "[ERROR] WoW is running. Quit it first, or pass --force."
  exit "$EXIT_GAME_RUNNING"
fi

COPIED=0
CHANGE_MARK="$(mktemp)"
trap 'rm -f "$CHANGE_MARK"' EXIT
BACKED_UP=0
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
  echo "[VERIFY] $PLATFORM matches local"
fi

ELAPSED=$(($(date +%s) - START_TIME))
if [ "$DRY" = 1 ]; then
  echo "[OK] dry run $MODE: $COPIED checked, nothing copied, $LABEL (${ELAPSED}s)"
else
  echo "[OK] $MODE: $COPIED copied, $LABEL (${ELAPSED}s)"
fi
