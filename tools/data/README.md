# data

Tables and numbers in csv, tsv and json files (or a pipe): `data show`, `head`, `tail`, `cols`, `count`, `where FILE 'price>100 and kind=="a"'`, `pick`, `sort`, `top`, `uniq`, `sum|avg|min|max|median|stats`, `group FILE COL --sum COL`, `convert --to json|csv|tsv|table`.

`data help COMMAND`, `data --words`, `--json` on any output.

License: MPL-2.0.

## Install
```
cnf install data
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s data     # with curl
```

## A short lesson
1. `data --help` shows every word of the tool.
2. `data --version` prints the version.
3. `data --words` lists the words for completion.
