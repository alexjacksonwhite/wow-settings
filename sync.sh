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
# Local workspace paths (repo)
# ----------------------------
LOCAL_SV="./SavedVariables"
LOCAL_ADDONS="./AddOns"

# ----------------------------
# Windows (Git Bash) paths
# ----------------------------
WIN_ROOT="/e/games/World of Warcraft/_retail_"
WIN_ACCOUNT="IHATELALA"
WIN_SV="$WIN_ROOT/WTF/Account/$WIN_ACCOUNT/SavedVariables"
WIN_ADDONS="$WIN_ROOT/Interface/AddOns"

# ----------------------------
# Steam Deck placeholders (fill in)
# ----------------------------
DECK_SV="/home/deck/Games/World of Warcraft/_retail_/WTF/Account/IHATELALA/SavedVariables/"
DECK_ADDONS="/home/deck/Games/World of Warcraft/_retail_/Interface/AddOns/"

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

  mkdir -p "$REMOTE_SV" 2>/dev/null || true
  cp -r "$LOCAL_SV"/. "$REMOTE_SV"/

  if [[ "$PLATFORM" == "deck" ]]; then
    if [[ ! -d "$LOCAL_ADDONS" ]]; then
      echo "[ERROR] Missing local AddOns: $LOCAL_ADDONS"
      exit 5
    fi
    mkdir -p "$REMOTE_ADDONS" 2>/dev/null || true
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
