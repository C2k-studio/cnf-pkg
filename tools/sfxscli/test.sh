#!/bin/sh
# sfxscli test: the standard words (version, help pages, a wrong word, exit codes) and the exact bytes of the WAV files of the three songs in examples/ (their md5 are
# the ones that the engine's own tests and its independent Python model agree with, the same on ARM64, x86-64 and Windows).
set -u
cd "$(dirname "$0")"
sh build.sh >/dev/null
A="$PWD/_out/sfxscli"
mkdir -p _out
fail() { echo "sfxscli test: $1"; exit 1; }
[ "$("$A" --version)" = "sfxscli $(cat VERSION)" ] || fail "--version"
"$A" help render | grep -q "^USAGE" || fail "help render has a USAGE part"
"$A" help render | grep -q "^EXAMPLES" || fail "help render has an EXAMPLES part"
"$A" rendr examples/one_note.trk 2> _out/err.txt; [ $? -eq 2 ] || fail "a wrong word is exit 2"
grep -q "did you mean:  sfxscli render" _out/err.txt || fail "did you mean"
"$A" render nofile.trk -o _out/x.wav 2> _out/err.txt; [ $? -eq 1 ] || fail "a missing file is exit 1"
check() { "$A" render "examples/$1.trk" -o "_out/$1.wav" > /dev/null || fail "render $1"; [ "$(md5sum "_out/$1.wav" | cut -d' ' -f1)" = "$2" ] || fail "the WAV file of $1 is not the expected one"; }
check fast_saw bb4086aac821128d1ac0d38817528c97
check one_note 9d18c80aa4c496569edf36fef681cb8a
check two_voices cda99ef100c596491897bfa520201d7a
"$A" info examples/fast_saw.trk | grep -q "22050 Hz" || fail "info of a song"
echo "sfxscli test: ok"
