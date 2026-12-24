#!/bin/bash
# batch_release.sh TOOL...: releases the tools one after the other: the version +1, test + build (release.sh), commit, push, GitHub release. A failure is told and the next one goes on.
# Needs: J2K_PATH (the libraries), JCMP (the compiler). The CHANGELOG of the tool says what changed (an "## Unreleased" heading at the top becomes the version).
export J2K_PATH=${J2K_PATH:-$HOME/Jcmp-libs/libs} TMPDIR=${TMPDIR:-/data/data/com.termux/files/usr/tmp} PATH=$HOME/Jcmp/bin:$PATH JCMP=${JCMP:-$HOME/Jcmp/bin/jcmp}
cd ~/cnf-pkg
python3 tools/check_consistency.py | tail -3                       # do the pieces of the tools agree? (told, not stopped)
for t in "$@"; do
  cd ~/cnf-pkg/tools/$t || { echo "$t: no folder"; continue; }
  old=$(cat VERSION)
  new=$(python3 -c "import sys; a=sys.argv[1].split('.'); a[-1]=str(int(a[-1])+1); print('.'.join(a))" "$old")
  changed=0
  for f in *.jex *.j; do [ -f "$f" ] || continue; if grep -q "return \"$old\"" "$f"; then sed -i "s/return \"$old\"/return \"$new\"/" "$f"; changed=1; fi; if grep -q "\"$t $old\\\\n\"" "$f"; then sed -i "s/\"$t $old\\\\n\"/\"$t $new\\\\n\"/" "$f"; changed=1; fi; done
  for f in *.jex *.j; do [ -f "$f" ] || continue; if grep -qi "version.*\"$old\"" "$f"; then sed -i "/[Vv]ersion/ s/\"$old\"/\"$new\"/" "$f"; changed=1; fi; done
  for f in *.jex *.j; do [ -f "$f" ] || continue; sed -i "s/$t $old/$t $new/g" "$f"; done          # "# NAME X" of --words and "NAME X" of --version
  if [ $changed = 0 ]; then echo "$t: version string $old not found in the source: skipped"; continue; fi
  echo $new > VERSION; echo $new > LATEST
  if head -3 CHANGELOG.md | grep -q '^## Unreleased'; then sed -i "0,/^## Unreleased/s//## $new/" CHANGELOG.md
  elif grep -q '^## ' CHANGELOG.md; then sed -i "0,/^## /s//## $new\n* Built again with the libraries that were fixed (see the CHANGELOG of the library).\n\n## /" CHANGELOG.md; fi
  if ! bash release.sh $JCMP > $TMPDIR/br_$t.log 2>&1; then echo "$t: release.sh FAILED (see br_$t.log)"; continue; fi
  v=$(./dist/$t --version 2>/dev/null | head -1 | awk '{print $2}')
  [ "$v" = "$new" ] || { echo "$t: built version '$v' is not $new: skipped"; continue; }
  cd ~/cnf-pkg
  sed -i "s/^$t $old\$/$t $new/" versions.txt
  git add -A tools/$t versions.txt
  git commit -qm "$t $new

Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>"
  git push origin main > /dev/null 2>&1
  (cd tools/$t && gh release create $t-v$new dist/* --title "$t $new" --notes "See tools/$t/CHANGELOG.md" > /dev/null 2>&1) && echo "$t: $old -> $new RELEASED" || echo "$t: $new built, GitHub release FAILED"
done
echo BATCH-DONE
