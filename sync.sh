#!/bin/sh
# ./sync.sh
# Usage:
#   ./sync.sh pull {win|deck|mac}
#   ./sync.sh push {win|deck|mac}
#
# Syncs every client flavor folder (_retail_, _classic_beta_, ...) and, inside each,
# Interface/AddOns plus WTF/Account/<ACCOUNT>/SavedVariables for every account found.
#
# Behavior:
# - pull win:   pulls SavedVariables + AddOns from Windows -> local
# - pull deck:  pulls SavedVariables + AddOns from Steam Deck -> local
# - push win:   pushes SavedVariables ONLY (never AddOns) from local -> Windows
# - push deck:  pushes SavedVariables + AddOns from local -> Steam Deck
# - pull mac:   pulls SavedVariables + AddOns from the MacBook -> local
# - push mac:   pushes SavedVariables + AddOns from local -> MacBook
#
# The MacBook has no Blizzard_* addon folders, so for mac they are never copied to it, and each
# addon folder is replaced whole, so files an addon update removed do not linger.
#
# push only writes into flavor and account folders that already exist on the target.
# POSIX sh: runs under dash, busybox, and bash.

set -eu

MODE="${1:-}"
PLATFORM="${2:-}"

case "$MODE/$PLATFORM" in
  pull/win | pull/deck | pull/mac | push/win | push/deck | push/mac) ;;
  *)
    echo "Usage: $0 {pull|push} {win|deck|mac}"
    exit 2
    ;;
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
LOCAL_ROOT="."
WIN_ROOT="/f/games/World of Warcraft"
DECK_ROOT="/home/deck/Games/World of Warcraft"
MAC_ROOT="/Applications/World of Warcraft"
BLIZZARD_ADDON_GLOB="Blizzard_*"
GITKEEP=".gitkeep"

EXIT_NO_INSTALL=3
EXIT_NOTHING_SYNCED=4

# copy_dir_contents SRC DST: copies everything except a .gitkeep the destination did not already have.
copy_dir_contents() {
  mkdir -p "$2"
  if [ -e "$2/$GITKEEP" ]; then
    cdc_had_keep=1
  else
    cdc_had_keep=0
  fi
  cp -R "$1"/. "$2"/
  if [ "$cdc_had_keep" = 0 ]; then
    rm -f "${2:?}/$GITKEEP"
  fi
}

# copy_addons SRC DST: replaces each addon folder whole and skips Blizzard's own.
copy_addons() {
  mkdir -p "$2"
  for ca_addon in "$1"/*/; do
    [ -d "$ca_addon" ] || continue
    ca_name="$(basename "$ca_addon")"
    # shellcheck disable=SC2254
    case "$ca_name" in
      $BLIZZARD_ADDON_GLOB) continue ;;
    esac
    rm -rf "${2:?}/$ca_name"
    cp -R "$ca_addon" "$2/$ca_name"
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
    if [ "$PLATFORM" = mac ]; then
      copy_addons "$sf_src/$ADDONS_SUBPATH" "$sf_dst/$ADDONS_SUBPATH"
    else
      copy_dir_contents "$sf_src/$ADDONS_SUBPATH" "$sf_dst/$ADDONS_SUBPATH"
    fi
    echo "[COPY] $3/$ADDONS_SUBPATH"
    COPIED=$((COPIED + 1))
  fi

  for sf_account_dir in "$sf_src/$ACCOUNTS_SUBPATH"/*/; do
    [ -d "$sf_account_dir$SV_DIRNAME" ] || continue
    sf_account="$(basename "$sf_account_dir")"
    if [ "$5" = 1 ] && [ ! -d "$sf_dst/$ACCOUNTS_SUBPATH/$sf_account" ]; then
      echo "[SKIP] $3/$ACCOUNTS_SUBPATH/$sf_account: account not found at $2"
      continue
    fi
    copy_dir_contents "$sf_account_dir$SV_DIRNAME" "$sf_dst/$ACCOUNTS_SUBPATH/$sf_account/$SV_DIRNAME"
    echo "[COPY] $3/$ACCOUNTS_SUBPATH/$sf_account/$SV_DIRNAME"
    COPIED=$((COPIED + 1))
  done
}

# sync_all SRC_ROOT DST_ROOT WITH_ADDONS REQUIRE_DST
sync_all() {
  for sa_flavor_dir in "$1"/_*_/; do
    [ -d "$sa_flavor_dir" ] || continue
    sync_flavor "$1" "$2" "$(basename "$sa_flavor_dir")" "$3" "$4"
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

COPIED=0

if [ "$MODE" = "pull" ]; then
  sync_all "$REMOTE_ROOT" "$LOCAL_ROOT" 1 0
  LABEL="SavedVariables + AddOns ($PLATFORM -> local)"
elif [ "$PLATFORM" != "win" ]; then
  sync_all "$LOCAL_ROOT" "$REMOTE_ROOT" 1 1
  LABEL="SavedVariables + AddOns (local -> $PLATFORM)"
else
  sync_all "$LOCAL_ROOT" "$REMOTE_ROOT" 0 1
  LABEL="SavedVariables ONLY (local -> win)"
fi

if [ "$COPIED" -eq 0 ]; then
  echo "[ERROR] Nothing was synced: no matching flavor or account folders found."
  exit "$EXIT_NOTHING_SYNCED"
fi

echo "[OK] $MODE: $COPIED copied, $LABEL"
