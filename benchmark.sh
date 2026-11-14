#!/bin/sh
# ./benchmark.sh
# Usage:
#   ./benchmark.sh win                          # 3 dry runs each of pull and push (copies nothing)
#   ./benchmark.sh deck --runs=5                # 5 runs each
#   ./benchmark.sh win --real                   # really copy: pull overwrites local, push overwrites the target
#   ./benchmark.sh win --real --addons-only     # extra args after the platform go to sync.sh
#   WIN_ROOT=/mnt/f/games/"World of Warcraft" ./benchmark.sh win --dry
#   ./benchmark.sh mac --runs=10 > .scratch/bench.txt &    # background
#
# Times ./sync.sh pull and ./sync.sh push for one platform, pull first so push sends what was just pulled.
# Default is --dry, which times the comparison pass only. --real times the actual copy and, for push,
# the post-push verify. Prints per-run seconds, then min / median / mean per mode.
# Needs GNU or recent busybox date (%N). POSIX sh: runs under dash, busybox, and bash.

set -eu

PLATFORM="${1:-}"
USAGE="Usage: $0 {win|deck|mac} [--runs=N] [--dry|--real] [sync.sh options]"
case "$PLATFORM" in
  win | deck | mac) shift ;;
  *)
    echo "$USAGE" >&2
    exit 2
    ;;
esac

DEFAULT_RUNS=3
NS_PER_MS=1000000
MS_PER_S=1000
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

RUNS="$DEFAULT_RUNS"
REAL=0
PASS=""
for arg in "$@"; do
  case "$arg" in
    --runs=*) RUNS="${arg#--runs=}" ;;
    --real) REAL=1 ;;
    --dry) REAL=0 ;;
    *) PASS="$PASS $arg" ;;
  esac
done

case "$RUNS" in
  '' | *[!0-9]* | 0)
    echo "[ERROR] --runs needs a positive integer" >&2
    exit 2
    ;;
esac

[ "$REAL" = 0 ] && PASS="$PASS --dry"

now_ms() {
  echo $(($(date +%s%N) / NS_PER_MS))
}

fmt_ms() {
  printf '%d.%03d' $(($1 / MS_PER_S)) $(($1 % MS_PER_S))
}

# bench MODE: runs sync.sh MODE PLATFORM RUNS times and prints timings.
bench() {
  mode="$1"
  times=""
  i=1
  while [ "$i" -le "$RUNS" ]; do
    start="$(now_ms)"
    # shellcheck disable=SC2086
    if ! "$SCRIPT_DIR/sync.sh" "$mode" "$PLATFORM" $PASS >/dev/null; then
      echo "[ERROR] sync.sh $mode $PLATFORM failed on run $i" >&2
      exit 1
    fi
    elapsed=$(($(now_ms) - start))
    printf '%s run %d: %ss\n' "$mode" "$i" "$(fmt_ms "$elapsed")"
    times="$times $elapsed"
    i=$((i + 1))
  done

  # shellcheck disable=SC2086
  sorted="$(printf '%s\n' $times | sort -n)"
  min="$(printf '%s\n' "$sorted" | sed -n '1p')"
  median="$(printf '%s\n' "$sorted" | sed -n "$(((RUNS + 1) / 2))p")"
  sum=0
  for t in $times; do sum=$((sum + t)); done
  printf '%s min %ss  median %ss  mean %ss\n\n' "$mode" "$(fmt_ms "$min")" "$(fmt_ms "$median")" "$(fmt_ms $((sum / RUNS)))"
}

if [ "$REAL" = 1 ]; then
  echo "[BENCH] $PLATFORM, $RUNS run(s), REAL copy"
else
  echo "[BENCH] $PLATFORM, $RUNS run(s), dry"
fi
bench pull
bench push
