# files

A few things the shell's own `cp`, `mv` and `rm` do not do.

```
files ls [DIR]            name, kind and size, biggest last
files du [DIR]             the size of each entry, folders too, biggest first, with a total
files trash PATH...        move to the trash can (~/.trash) instead of deleting
files trash -list          what is in the trash can
files restore NAME         bring it back from the trash can
files empty-trash          remove everything in the trash can for good
files dup DIR               files in DIR that are exact copies of one another
```

* **`files ls` / `files du`** show sizes the way a person reads them (`12.3 MB`, not a long number), and add up a folder's whole size.
* **`files trash`** deletes by moving to `~/.trash` instead of removing the file, so `files restore NAME` can bring it back — until
  `files empty-trash` is run on purpose.
* **`files dup`** compares the *content* of every file in a folder (not the name) and shows which ones are exact copies, so you can
  see what is safe to remove.

```
sh build.sh      # JCMP=path chooses the compiler
sh test.sh
```

**Licence:** Mozilla Public License 2.0 (`LICENSE` in this folder).

## Install
```
cnf install files
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s files     # with curl
```

## A short lesson
1. `files du` in a folder you think is too big: the biggest things are at the top.
2. `files dup Downloads` to see which downloads you kept twice.
3. `files trash old.txt` instead of `rm old.txt` — if you change your mind, `files restore old.txt` brings it back.
