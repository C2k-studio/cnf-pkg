# dd

Copy and convert a file in blocks with the operands of GNU dd: if of bs ibs obs count skip seek conv=notrunc,sync,noerror status=none|noxfer|progress. Sizes take c w b k K kB M MB G GB. The report (records in/out, bytes, time) goes to stderr like GNU dd.

Test: `sh test.sh` (expected files and records lines come from the system dd).
