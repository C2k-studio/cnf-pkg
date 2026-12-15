#!/bin/sh
# builds task into _out/task (needs jexcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" task.jex -o _out/task
echo "built _out/task"
