#!/bin/sh
# release.sh COMPILER LIBRARY_FOLDER VERSION : the compiler of a release of github.com/C2k-studio/Jexcmp as the tool jexcmp of cnf-pkg:
#   dist/jexcmp (the program), dist/jexcmp-files.tar (its folder Library, the pair of the compiler, and the extension of coderin) and SHA256SUMS.
#   Then: gh release create jexcmp-vX.Y.Z.W dist/* --repo C2k-studio/cnf-pkg --title ...
set -eu
cd "$(dirname "$0")"
JC=$1; LIB=$2; VER=$3
[ "$("$JC" -version | cut -d' ' -f2)" = "$VER" ] || { echo "release: $JC is not version $VER"; exit 1; }
[ "$(cat "$LIB/VERSION")" = "$VER" ] || { echo "release: the library is not $VER"; exit 1; }
rm -rf dist; mkdir dist
cp "$JC" dist/jexcmp
( cd "$(dirname "$LIB")" && tar cf "$OLDPWD/dist/jexcmp-files.tar" "$(basename "$LIB")" -C "$OLDPWD/../.." --transform "s,^extensions/jcmp,coderin-extensions/jcmp," extensions/jcmp )
echo "$VER" > VERSION; echo "$VER" > LATEST
( cd dist && sha256sum jexcmp jexcmp-files.tar > SHA256SUMS )
sh ./test.sh
( cd dist && ls -l )
