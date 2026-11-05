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
# POSIX sh: runs under dash, busybox, and bash.

set -eu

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
GITKEEP=".gitkeep"

EXIT_NO_INSTALL=3
EXIT_NOTHING_SYNCED=4
EXIT_GAME_RUNNING=5
EXIT_VERIFY_FAILED=6

WOW_PROCESS_PATTERN="World of Warcraft.app/Contents/MacOS/World of Warcraft"
BACKUP_ROOT="$LOCAL_ROOT/.scratch/backups"
BACKUP_DIR="$BACKUP_ROOT/$(date +%Y%m%d-%H%M%S)-$PLATFORM"

# report_diff SRC DST: lists files that differ or exist on only one side, ignoring .gitkeep.
report_diff() {
  if [ ! -d "$2" ]; then
    echo "  new directory: $2"
    return 0
  fi
  diff -rq "$1" "$2" | grep -v -F "$GITKEEP" | sed 's/^/  /' || true
}

# warn_newer SRC DST: lists DST files that differ from SRC and are newer, which a copy would overwrite.
warn_newer() {
  [ -d "$2" ] || return 0
  find "$1" -type f | while IFS= read -r wn_src; do
    wn_dst="$2/${wn_src#"$1"/}"
    if [ -f "$wn_dst" ] && ! cmp -s "$wn_src" "$wn_dst" && [ -n "$(find "$wn_dst" -prune -newer "$wn_src")" ]; then
      echo "  [NEWER] $wn_dst"
    fi
  done
}

# backup_sv SRC REL: saves the destination SavedVariables folder SRC under BACKUP_DIR/REL before a push overwrites it.
backup_sv() {
  [ -d "$1" ] || return 0
  mkdir -p "$BACKUP_DIR/$2"
  cp -Rp "$1"/. "$BACKUP_DIR/$2"/
  BACKED_UP=$((BACKED_UP + 1))
  echo "[BACKUP] $2 -> $BACKUP_DIR/$2"
}

# copy_dir_contents SRC DST: copies everything except a .gitkeep the destination did not already have.
copy_dir_contents() {
  warn_newer "$1" "$2"
  if [ "$DRY" = 1 ]; then
    report_diff "$1" "$2"
    return 0
  fi
  mkdir -p "$2"
  if [ -e "$2/$GITKEEP" ]; then
    cdc_had_keep=1
  else
    cdc_had_keep=0
  fi
  cp -Rp "$1"/. "$2"/
  if [ "$cdc_had_keep" = 0 ]; then
    rm -f "${2:?}/$GITKEEP"
  fi
}

# copy_addons SRC DST: replaces each addon folder whole and skips Blizzard's own.
copy_addons() {
  [ "$DRY" = 1 ] || mkdir -p "$2"
  for ca_addon in "$1"/*/; do
    [ -d "$ca_addon" ] || continue
    ca_name="$(basename "$ca_addon")"
    # shellcheck disable=SC2254
    case "$ca_name" in
      $BLIZZARD_ADDON_GLOB) continue ;;
    esac
    if [ "$DRY" = 1 ]; then
      report_diff "$ca_addon" "$2/$ca_name"
      continue
    fi
    rm -rf "${2:?}/$ca_name"
    cp -Rp "$ca_addon" "$2/$ca_name"
  done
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
    if [ "$REPLACE_ADDONS" = 1 ]; then
      copy_addons "$sf_src/$ADDONS_SUBPATH" "$sf_dst/$ADDONS_SUBPATH"
    else
      copy_dir_contents "$sf_src/$ADDONS_SUBPATH" "$sf_dst/$ADDONS_SUBPATH"
    fi
    COPIED=$((COPIED + 1))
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
    COPIED=$((COPIED + 1))
  done
}

# sync_all SRC_ROOT DST_ROOT WITH_ADDONS REQUIRE_DST
sync_all() {
  for sa_flavor_dir in "$1"/_*_/; do
    [ -d "$sa_flavor_dir" ] || continue
    sa_flavor="$(basename "$sa_flavor_dir")"
    [ -z "$FLAVOR" ] || [ "$FLAVOR" = "$sa_flavor" ] || continue
    sync_flavor "$1" "$2" "$sa_flavor" "$3" "$4"
  done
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
  sync_all "$LOCAL_ROOT" "$REMOTE_ROOT" "$WITH_ADDONS" 1 >"$verify_log"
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

if [ "$DRY" = 1 ]; then
  echo "[OK] dry run $MODE: $COPIED checked, nothing copied, $LABEL"
else
  echo "[OK] $MODE: $COPIED copied, $LABEL"
fi
