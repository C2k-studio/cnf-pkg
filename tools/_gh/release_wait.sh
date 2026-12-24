#!/bin/bash
# release_wait.sh LOG TOOL...: waits until the batch that writes LOG says BATCH-DONE, then releases the TOOLs with batch_release.sh and writes the result to LOG.again
# (the list of the tools that still fail is the last line, "STILL-FAILING: ..."). Run it in the background: nohup bash tools/_gh/release_wait.sh LOG TOOL... &
LOG=$1; shift
until grep -q BATCH-DONE "$LOG" 2>/dev/null; do sleep 20; done
bash ~/cnf-pkg/tools/_gh/batch_release.sh "$@" > "$LOG.again" 2>&1
echo "STILL-FAILING: $(awk -F: '/FAILED|skipped/ {printf "%s ", $1}' "$LOG.again")" >> "$LOG.again"
