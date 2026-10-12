#!/usr/bin/env bash
# ./sync.sh
# Usage:
#   ./sync.sh pull {win|deck}
#   ./sync.sh push {win|deck}
#
# Behavior:
# - pull win:   pulls SavedVariables + AddOns from Windows -> local
# - pull deck:  pulls SavedVariables + AddOns from Steam Deck -> local
# - push win:   pushes SavedVariables ONLY (never AddOns) from local -> Windows
# - push deck:  pushes SavedVariables + AddOns from local -> Steam Deck

set -euo pipefail

MODE="${1:-}"
PLATFORM="${2:-}"

if [[ "$MODE" != "pull" && "$MODE" != "push" ]] || [[ "$PLATFORM" != "win" && "$PLATFORM" != "deck" ]]; then
  echo "Usage: $0 {pull|push} {win|deck}"
  exit 2
fi

# ----------------------------
# Flavor and account (mirrors the game directory layout)
# ----------------------------
FLAVOR="_retail_"
ACCOUNT="IHATELALA"
SV_SUBPATH="WTF/Account/$ACCOUNT/SavedVariables"
ADDONS_SUBPATH="Interface/AddOns"

# ----------------------------
# Local workspace paths (repo)
# ----------------------------
LOCAL_SV="./$FLAVOR/$SV_SUBPATH"
LOCAL_ADDONS="./$FLAVOR/$ADDONS_SUBPATH"

# ----------------------------
# Windows (Git Bash) paths
# ----------------------------
WIN_ROOT="/f/games/World of Warcraft/$FLAVOR"
WIN_SV="$WIN_ROOT/$SV_SUBPATH"
WIN_ADDONS="$WIN_ROOT/$ADDONS_SUBPATH"

# ----------------------------
# Steam Deck placeholders (fill in)
# ----------------------------
DECK_ROOT="/home/deck/Games/World of Warcraft/$FLAVOR"
DECK_SV="$DECK_ROOT/$SV_SUBPATH/"
DECK_ADDONS="$DECK_ROOT/$ADDONS_SUBPATH/"

# ----------------------------
# Copy helper (exists check + nicer errors)
# ----------------------------
copy_dir_contents() {
  local SRC="$1"
  local DST="$2"
  local LABEL="$3"

  if [[ ! -d "$SRC" ]]; then
    echo "[ERROR] Missing source dir ($LABEL): $SRC"
    exit 3
  fi

  mkdir -p "$DST"
  cp -r "$SRC"/. "$DST"/
}

get_remote_paths() {
  case "$PLATFORM" in
    win)
      REMOTE_SV="$WIN_SV"
      REMOTE_ADDONS="$WIN_ADDONS"
      ;;
    deck)
      REMOTE_SV="$DECK_SV"
      REMOTE_ADDONS="$DECK_ADDONS"
      ;;
  esac
}

pull() {
  get_remote_paths
  copy_dir_contents "$REMOTE_SV" "$LOCAL_SV"  "$PLATFORM SavedVariables -> local"
  copy_dir_contents "$REMOTE_ADDONS" "$LOCAL_ADDONS" "$PLATFORM AddOns -> local"
  echo "[OK] Pulled SavedVariables + AddOns ($PLATFORM -> local)"
}

push() {
  get_remote_paths

  if [[ ! -d "$LOCAL_SV" ]]; then
    echo "[ERROR] Missing local SavedVariables: $LOCAL_SV"
    exit 4
  fi

  # Never create the destination tree. A missing game install means the paths
  # above are wrong; silently building E:\games\... and reporting [OK] hides it.
  if [[ ! -d "$(dirname "$REMOTE_SV")" ]]; then
    echo "[ERROR] No game install at: $(dirname "$REMOTE_SV")"
    echo "        Check WIN_ROOT / DECK_SV at the top of this script."
    exit 6
  fi

  mkdir -p "$REMOTE_SV"
  cp -r "$LOCAL_SV"/. "$REMOTE_SV"/

  if [[ "$PLATFORM" == "deck" ]]; then
    if [[ ! -d "$LOCAL_ADDONS" ]]; then
      echo "[ERROR] Missing local AddOns: $LOCAL_ADDONS"
      exit 5
    fi
    mkdir -p "$REMOTE_ADDONS"
    cp -r "$LOCAL_ADDONS"/. "$REMOTE_ADDONS"/
    echo "[OK] Pushed SavedVariables + AddOns (local -> deck)"
  else
    echo "[OK] Pushed SavedVariables ONLY (local -> win)"
  fi
}

if [[ "$MODE" == "pull" ]]; then
  pull
else
  push
fi
