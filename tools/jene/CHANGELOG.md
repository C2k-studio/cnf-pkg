# Changelog

## 0.2.6
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.2.5
* **Added: `jene completion bash|zsh`**: the script that completes the commands and flags of `jene` from `jene --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).
* **Changed: the 4 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.2.4
* **Added: `jene --words`** (the words of the tool for the shell and the guess: `# jene 0.2.4`, then `cmd` / `arg` / `flag` lines; docs/CLI-STANDARD.md section 11): it was the one of the 10 tools of the catalog that did not have it. The version is 0.2.4.

## 0.2.3 (2026-12-13)
* **Added: a wrong option** is marked with `^`, the word that was meant is named, the options are listed, exit 2 (docs/CLI-STANDARD.md); `test_cli.sh`.

## 0.2.2
* **Added:** `--help` ends with examples.
## 0.2.1
* **Changed:** builds with `jexcmp` (the old name jcmp is gone).

## 0.2.0
* **Added:** `jene setup NAME [-term|-2d|-pro]`, a whole project at once (stage E3 of the plan of the engine): the folders `src assets (sprites images audio fonts) lib scenes shaders bin`, and a starter: `-term` the game of the terminal; `-2d` a world of tiles with a body that falls and jumps, a camera that follows it, and a sprite (`assets/sprites/hero.png`); `-pro` the same with a README. `-3d` says it waits for the 3D part of the engine. The `-2d` starter needs the libraries png, sprite, tilemap and phys2d (`jex lib install NAME`).

## 0.1.4
* **Fixed:** a new project showed an almost black screen (a very dark field and a tiny square); the template now has a bright blue field, a white frame and a bigger yellow square that moves with all four arrows.

## 0.1.3
* **Changed:** a new project has `src/main.jex` (the file name of Jex programs is `.jex`; it was `.jk`).

## 0.1.2
* **Changed:** the texts say `ex install jexcmp` for the compiler (jene is not a part of the compiler install).

## 0.1.1
* **Changed:** the texts say that jene is a part of jex (it comes with `ex install jex`).

## 0.1.0
* **Added:** `jene` as a tool of ex-pkg (it was in the repository of the engine): `jene -c NAME` (a project folder with a game that runs), `-b` (build), `-rc` (run in the console), `-rec` (reset the cache), `--version`; the help is in the standard look (lines of at most 38 characters); a missing compiler says `ex install jex`.
