# fcode changelog

## 0.9.17
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.9.16
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.9.15
* **Changed: the dark scheme is brighter** (owner, 2026-12-24: "it is faint"): comments `#7D8590` -> `#A0AAB6`, the line numbers `#7D8590` -> `#8E99A6`, text `#F2F2F2` -> `#F5F5F5`, the selection `#3C4666` -> `#44508A` (`fc_conf.j`).
* **Changed: the line of keys is bold and can be tapped**: the key is reversed and bold, the word is bold; a click (a tap in the app) on a hint runs its action: Save, Quit, Find, Goto, Undo, Copy, Cut, Paste, Commands (and Compile / Run / Build+Run when the menu bar is on). The places of the hints are kept by the drawing (`hb_act`, `hb_x0`, `hb_x1`) and read in `on_mouse` (`fc_mouse.j`).
* **Fixed: a few letters sent at once that end with `(`, `[` or `{`** (a keyboard that sends a word, not a key) get their pair too: `call(` gives `call()` with the cursor between (`K_TEXT` in `fcode.jex`); before, only a single typed bracket did.
* **Tests:** `pair_click_test.py` (pty, 4 checks: pairs and step-over by keys, a burst `call(` -> `call()`, `(` -> `()`, a tap on the first hint saves) in `test.sh`.

## 0.9.14
* **Fixed: the first line of `fcode --words` had no version** (it said `# fcode`; the form of the other tools, docs/CLI-STANDARD.md section 11 and the test of each, is `# fcode VERSION`): now `# fcode 0.9.14`. Test in `test.sh`.

## 0.9.13
* The standard of the command line (docs: CLI-STANDARD): `--words` (commands, arguments, flags) and a USAGE page.

## 0.9.12 (2026-12-15)
* **Changed: the name exshell is cmf** (the variable for the app is CMF_API, the texts say cmf); needs the app cmf 0.1.176 or newer (package com.cmf.term).

## 0.9.10 (2026-12-07)
* **Fixed:** the snippet `for` gives the counting loop `for i = 0 < n; i++ { }` (the old `for i in 0..n` was removed from the language); new snippets `pool`, `usingmem`, `target`. The list of words is read from jexcmp 1.2.46.0 or newer, which knows `pool`, `alloc`, `free`, `#target`, `#start`, `#define`, `#!nostd` (colour and completion).

## 0.9.9 (2026-12-06)
* **Fixed:** the cursor stood in the wrong column after a wide letter (Japanese, Chinese, Korean, fullwidth forms, emoji take two columns); the line numbers, the tap on the text and Up / Down were shifted the same way. The marks that take no column (the Thai vowels and tone marks, combining accents, zero width spaces) are known by a table. Test `cursor_test.py`.
* **Fixed:** a very long line (a minified file: 480,000 letters) took a second for every key; only the part on the screen is coloured and searched now (3 ms).
* **Fixed:** the cursor loses its column in a short line: Up / Down / PageUp / PageDown keep the column they want while the cursor goes through short lines.
* **Changed:** on a line wider than the screen the view moves by half a screen when the cursor leaves it (it moved a column at every key). A swipe scrolls 3 lines, and up to 12 when the swipe is fast. New: Ctrl-Up / Ctrl-Down scroll the view by a line and leave the cursor. Test `scroll_test.py`.
* **Plan:** `PLAN.md` (step 5, wrapping of long lines, is not built yet).

## 0.9.8
* **Changed:** the keyboard key by key (raw mode) is `Term::raw_on` / `raw_keys` / `raw_full` / `raw_off` of the library, not a copy of the termios code.
* **Changed:** system calls are made by name (`Sys::tty_get`, `Sys::read_at` ...) instead of by number.
* **Changed:** the old `str(x)` is `stg(x)` in the source (`str` stops working in jexcmp 1.2.42.0).

## 0.9.7
* **Changed:** the addresses of the repository are `C2k-studio` now (the organisation was renamed); the old ones still lead to the same place.

## 0.9.6
* **Changed:** `fcode -ex` downloads with `jurl` (it asked for `jget`, which is gone).

## 0.9.5
* **Added (as in VS Code):** the status line shows the function, struct or enum the cursor is in (`[main]`). **F6** go to a symbol (a list with line numbers), **F12** go to the definition of the word under the cursor, **F7** list every line that has the same word (pick one to jump there). The same three are in the command palette (Go to symbol, Go to definition, references).

## 0.9.4
* **Fixed:** a prompt wider than the screen (the list of examples of File > Examples is 66 letters) wrapped at the bottom row and scrolled the screen up at every key, so a screenful of the same line was left behind (`ex7.jpg`). A prompt that is too long now shows its end, cut to the width.
* **Added:** a bracket and its mate (`( ) [ ] { }`) have a soft colour when the cursor is on one of them (or just after it), also over many lines.
* **Added:** every place of the word that was searched for is shown with a soft colour, and the message says how many there are (`found: foo  (4 in the text ...)`). A word with no capital letter is searched without caring about the case (smart case). `Ctrl-F` and Enter with nothing typed searches the same word again (the next place). `Esc` hides the places first; a change of the text hides them too.

## 0.9.3
* **Added:** the words fcode colours and completes now come from `jexcmp -words` itself (built fresh every build by `gen_words.sh`), so a new word of Jex shows up here without anyone copying a list by hand; an older compiler falls back to a fixed copy. A sideways drag (or a tilt wheel) now scrolls a line that is wider than the screen, instead of only the arrow keys reaching past the edge.

## 0.9.2
* **Added:** the colouring and the Tab-completion of the editor know `view<T>` and `move`, two words of Jex it did not colour before.

## 0.9.1
* **Added:** `--help` ends with examples.
## 0.9.0
* **Added (colours):** the newest words of Jex (`fnv fnf fnd flt str loop xor local`), types and names that start with a capital (`Map`, your structs, `Fs::`), the names of functions, `jout`, `#import`, `/* */` on a line, and the `{value}` inside a text. A scheme may set `function = #RRGGBB`.
* **Added (snippets):** `fnv fnf fn list lp fori` and, with the extension of `jexcmp`, `stl words map grid game save jin jerr far`; the Tab words name the new libraries; run commands use `jexcmp` (`check`, `fmt`).
* **Fixed:** a snippet that writes `"\n"` into the code put a real new line there (the file's `\\n` is now the two letters); `main` makes `fnv main()`.


## 0.8.2
* **Added:** in the app of exshell, a hold and a drag of the finger selects in fcode like a mouse drag, and the little bar (Copy / Cut / Paste) that comes after sends the keys of fcode; fcode tells the app its keys (`ESC ] 7777 ; clipkeys ; 3 ; 24 ; 22 BEL`).

## 0.8.1
* **Added:** Ctrl-V pastes what is in the clipboard of the phone (text copied outside the editor too) when fcode runs in the app of exshell.
* **Fixed:** on a narrow screen the file tree swallowed Ctrl-Q and Ctrl-S (the editor could not be left while the tree was open); a folder in the tree had no name.

## 0.8.0
* **Added:** commands by id (a bindings file may name `workbench.action.files.save` or the short name); tabs with a tab line (Ctrl-PageUp / Ctrl-PageDown, Ctrl-W closes); a picker with the command palette (Ctrl-E) and quick open (Ctrl-P); replace, comment (Ctrl-/), move and copy lines; many cursors (Ctrl-D adds the next match); a file tree (Ctrl-B); a recovery copy of unsaved edits, offered when the file is opened again.
* **Fixed:** the file tree crashed the editor when opened (a list was never set at start); Ctrl-B could not be rebound because it was fixed in the code (now a normal default binding).

## 0.7.1
* **Added:** none.
* **Fixed:** in the exshell app the text could not be seen (a white scheme was chosen by itself, and the app drew its white as dark).

## 0.7.0
* **Added:** several files at once (`fcode a b`), Alt+Right / Alt+Left moves between them.
* **Fixed:** pasted code got new indentation on every line; large files were very slow or seemed to hang (open, save, undo, delete); a folder or a binary file opened as text; `.jex` files were not checked or compiled; a word where a number was wanted (go to line, settings) closed the editor.

## 0.6.0
* **Changed:** the editor `coderin` is called **fcode**; its settings and extensions are read from `~/.config/fcode/`, and from `~/.config/coderin/` when there is no new folder. `coderin` is the old name of the same program.
* **Fixed:** none.

## 0.5.2
* **Added:** none.
* **Fixed:** on a narrow screen (a phone) the line of keys at the bottom was longer than the screen, wrapped and scrolled the text away: what was typed could not be seen. Only the keys that fit are shown now.

## 0.5.1
* **Added:** the look comes from `jaric settings` (the file `~/.config/jaric/settings`, `coderin = devcpp|dark|light|mono|amber`) when the settings of coderin do not say; in the Jaric app with no setting at all the look is Dev-C++ (devcpp). The settings of coderin itself come first.
* **Fixed:** none.

## 0.5.0
* **Added:** the look of Dev-C++: the colour scheme `devcpp` (white page, navy keywords) with a **menu bar** (F10, or a touch: File, Edit, Search, Run, Help; arrows and Enter); **compile and run** from the editor: F9 compiles (`jcmp`), F11 compiles and runs, F5 runs, the log or the output shows in a pane under the text (Esc closes it), the lines with an error get a red number and F8 goes to the next error; **examples** (File > Examples: hello, loops, struct, read a file, arguments); the function keys F1-F12 are read (also from the key rows of the Jaric app); `set menubar on` gives the menu bar and the keys to any scheme.
* **Fixed:** none.

## 0.4.2
* Esc leaves (a second Esc when there are unsaved changes), like Ctrl-Q; an open menu or prompt takes the Esc first.

## 0.4.1
* --help and -V work (the standard of the tools: docs/STANDARD.md)

## 0.3.0
* Extensions: undo / redo (Ctrl-Z, Ctrl-Y) and j2k (snippets and the completion of a word with Tab); `extensions = undo j2k` in the settings.

## 0.2.0
* The mouse (click, drag, double click, wheel), brackets and quotes closed for you, the command bar (Ctrl-E), settings, key bindings and colour schemes in ~/.config/coderin/ (as micro), the keys shown under the text (as nano), 4 colour schemes.

## 0.1.0
* First release: edit, save, select (Shift + arrows), copy / cut / paste (also to the clipboard of the Jaric app), find, go to a line, colours for J2K, auto indent.

## 0.9.11 (2026-12-13)
* Extensions that you write: `~/.config/coderin/extensions/NAME/{snippets,words,commands}` and `DIR/coderin-extensions/NAME/` on the PATH; command bar `run NAME`, `extensions`.
* The j2k extension shows the errors of the compiler: after a save the lines with an error are marked, `next` / `check` in the command bar.
* A list of words under the cursor while typing (Down / Up / Tab / Enter / Esc), like VS Code.

## 0.4.0
* coderin -ex (extensions from the repository), your own extensions, errors of the compiler after a save, a list of words under the cursor, a background colour per scheme.
