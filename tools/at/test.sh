#!/bin/sh
set -eu
cd "$(dirname "$0")"
CLI_DIR="$PWD"
sh build.sh >/dev/null
P="$PWD/_out/at"
[ "$("$P" --version)" = "at $(cat VERSION)" ] || { echo "at test: --version differs from VERSION"; exit 1; }
"$P" --help >/dev/null || { echo "at test: --help"; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
export AT_DIR="$T/at"
want() { [ "$2" = "$3" ] || { echo "at test: $1"; echo "--- wanted"; echo "$2"; echo "--- got"; echo "$3"; exit 1; }; }
want "an empty list" "no jobs   (at +10m COMMAND)" "$("$P" -l)"
"$P" +1s echo first_job >/dev/null
"$P" +1h echo far_job >/dev/null
case "$("$P" -l)" in *"1  "*waiting*"echo first_job"*"2  "*waiting*"echo far_job"*) ;; *) echo "at test: the list of two waiting jobs"; "$P" -l; exit 1;; esac
i=0; while [ $i -lt 40 ]; do case "$("$P" -l)" in *"done  echo first_job"*) break;; esac; sleep 0.25; i=$((i+1)); done
case "$("$P" -l)" in *"done  echo first_job"*) ;; *) echo "at test: job 1 did not run"; "$P" -l; exit 1;; esac
want "the output of a job" "first_job" "$("$P" -c 1)"
want "cancel" "job 2 cancelled" "$("$P" -d 2)"
"$P" -d 2 >/dev/null 2>&1 && { echo "at test: cancelling twice must fail"; exit 1; }
"$P" --clear
want "the finished job is cleared" "no jobs   (at +10m COMMAND)" "$("$P" -l)"
"$P" 25:00 echo x >/dev/null 2>&1 && { echo "at test: a bad time must fail"; exit 1; }
"$P" +5x echo x >/dev/null 2>&1 && { echo "at test: a bad unit must fail"; exit 1; }
"$P" +5m >/dev/null 2>&1 && { echo "at test: no command must fail"; exit 1; }
"$P" -z >/dev/null 2>&1 && { echo "at test: an unknown option must fail"; exit 1; }
# the clock of the region: 07:00 with an offset of 420 minutes is 00:00 UTC
OUT=$(UTC_OFFSET=420 "$P" 07:00 echo x)
case "$OUT" in "job 3 at 07:00:00: echo x") ;; *) echo "at test: the region offset: $OUT"; exit 1;; esac
"$P" -d 3 >/dev/null
echo "at test: ok"
sh "$CLI_DIR/test_cli.sh" || exit 1
