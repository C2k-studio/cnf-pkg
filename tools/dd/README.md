# dd

Copy and convert a file in blocks with the operands of GNU dd: if of bs ibs obs count skip seek conv=notrunc,sync,noerror status=none|noxfer|progress. Sizes take c w b k K kB M MB G GB. The report (records in/out, bytes, time) goes to stderr like GNU dd.

Test: `sh test.sh` (expected files and records lines come from the system dd).

License: MPL-2.0.

## Install
```
cnf install dd
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s dd     # with curl
```

## A short lesson
1. `dd if=a of=b bs=1M` copies a file in 1 MB blocks.
2. `dd if=big of=part bs=1k count=4 skip=2` copies 4 KB, from the third block.
3. The report on stderr counts records in and out.
