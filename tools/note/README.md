# note: short notes

```
note                     the list of notes
note shop                read one
note add shop eggs       add a line (or:  command | note add NAME)
note add -d diary text   with the day and time before the line
note edit shop           in an editor ($EDITOR, else fcode)
note find eggs           the lines that hold the word
note rm shop             asks, then moves it to the folder .trash (-y does not ask)
```
Each note is a plain text file in `~/notes` (`NOTE_DIR` names another folder).

## Install
```
cnf install note
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s note     # with curl 
```
Both check the SHA-256 of the file before anything is installed. Update later with the same command.

## A short lesson
1. `note add english apple = แอปเปิล`.
2. `note english` reads it, `note find apple` finds it in all notes.
3. `note edit english` to change it.

## Build
```
sh build.sh            # JCMP=path chooses the compiler
sh test.sh
```

**Licence:** Mozilla Public License 2.0 (`LICENSE` in this folder).
