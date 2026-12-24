# Changelog

## Unreleased
* **Changed: the 12 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.1.1
* The standard of the command line (docs: CLI-STANDARD): `--words` and a USAGE page.

## 0.1.0 (2026-12-14, not released yet)
* **Added: fedcpk**, the tool for the person who looks after the packages: `check` (the upstream of every recipe; `--json`, `--bump`), `build` (runs the recipe), `test` (unpacks and runs the program), `new` (a recipe from a template), `help`, `--words`. It never publishes.
