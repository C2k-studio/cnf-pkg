#!/bin/sh
# check_catalog.sh: is every tool of cnf-pkg complete? For each folder tools/NAME that has a VERSION it checks:
#   1. the name is in tools.txt (cnf install reads that list: a tool that is not there cannot be installed: it happened to discli)
#   2. versions.txt has the same version as VERSION (the version that cnf upgrade offers)
#   3. the release NAME-vVERSION exists on GitHub (when gh is there and PUBLISHED=1: the owner's word is needed to publish, so this is a check, not a rule)
# Old names (the entries whose text starts with "Old name" / "(") are checked for 1 only. Exit 1 when something is wrong.
cd "$(dirname "$0")/.."
bad=0
rel=""
if [ "${CHECK_RELEASES:-0}" = 1 ]; then rel=$(git ls-remote --tags origin 2>/dev/null | sed 's#.*refs/tags/##' | sed 's#\^{}$##'); fi          # every tag of the repository (a release has one)
for d in tools/*/; do
    n=$(basename "$d")
    [ -f "$d/VERSION" ] || continue
    v=$(cat "$d/VERSION")
    if head -1 "$d/README.md" 2>/dev/null | grep -q "Moved" || sed -n 2,3p "$d/README.md" 2>/dev/null | grep -q "Moved\."; then continue; fi          # a pointer to a package (python)
    grep -q "^$n|" tools.txt || { echo "catalog: $n is not in tools.txt (it cannot be installed)"; bad=1; continue; }
    line=$(grep "^$n|" tools.txt | head -1)
    case "$line" in *"|Old name"*|*"|("*) continue ;; esac
    have=$(grep "^$n " versions.txt | head -1 | cut -d' ' -f2)
    [ "$have" = "$v" ] || { echo "catalog: $n has VERSION $v but versions.txt says '${have:-nothing}'"; bad=1; }
    if [ -n "$rel" ]; then echo "$rel" | grep -qx "$n-v$v" || { echo "catalog: no release $n-v$v on GitHub"; bad=1; }; fi
done
for n in $(grep -v '^#' tools.txt | cut -d'|' -f1); do
    [ -d "tools/$n" ] || echo "catalog (note): $n is in tools.txt but has no folder tools/$n (an old name, or a package of another repository)"
done
[ $bad = 0 ] && echo "catalog: ok"
exit $bad
