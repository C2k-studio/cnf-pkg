# Changelog

## 0.1.7
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.1.6
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.1.5
* **Added: `authcli completion bash|zsh`**: the script that completes the commands and flags of `authcli` from `authcli --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).

## 0.1.4
* **Changed: the lines of `authcli --help` are at most 38 columns** (docs/CLI-STANDARD.md, Screen): the long lines of the help text were broken at a word, a description after a label goes on the next line. Only the text of the help changed.

## 0.1.3
* The SQL of `authcli sync help supabase` can be run again and again: it drops the policy `own row` before it makes it (owner, 2026-12-20: `policy "own row" already exists` when the whole text was run a second time).
* **Bug fixed: `authcli sync` said only "Supabase said 403"** (owner, 2026-12-20). The cause: Supabase no longer gives the Data API rights on a table that the SQL editor made; the table needs `grant select, insert, update, delete on table authj_vault to authenticated;`. The SQL of `authcli sync help supabase` has the grant now, and a 403 says what to run. Checked on the project itself (anon, read only): `permission denied for table authj_vault (42501)`.
* The pictures (QR codes) are read with the libraries `<jpeg>` and `<qr>` of Jcmp-libs; the copies in this folder are gone (one home for each library).

## 0.1.2
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.1.1
* **Bug fixed: after `auth forget` the old vault of authj came back** (owner, 2026-12-20: `auth login` copied `~/.authj/vault` again and asked the old passphrase). `forget` now leaves a mark (`.no-migrate`); no copy is made while the mark or `vault.old` is there.
* **`authcli sync help supabase` shows the SQL in a box and asks `c`** (owner, 2026-12-19): on a screen the SQL is drawn in a box; press `c` and it goes to the clipboard (the app cmf, or any terminal that knows OSC 52), any other key goes on; `--copy` copies without asking; in a pipe it is plain text. The lines of the box are not in what is copied.
* **Bug fixed: the SQL of `authcli sync help supabase` broke when copied** (owner, 2026-12-19: `syntax error at or near "id"`): a long line was cut by the screen in the middle of `auth.uid()`. The SQL is now printed in short lines (30 letters at most), and a test checks that no line is longer.
* **Supabase is easier to connect** (owner, 2026-12-19: "connect authcli to supabase first"): `authcli sync setup supabase URL --signup` makes the user in Supabase Auth when it is not there (no dashboard step; when the project asks for a confirmed email it says so); the address can come from `AUTHCLI_SUPABASE_URL` (so `authcli sync setup supabase --signup` is enough); the setup tells at once when the login works but the table is missing; **`authcli sync test`** checks every step on its own (the project answers, the login, the table) and says which one is wrong. Tests with the pretend Supabase (`fake_supabase.py`: signup and settings added).

## 0.1.0
* **authcli: the new name of authj, a CLI in the style of gh** (owner, 2026-12-19; designed by the AI at his request, adjustable). `authcli auth login` (the name, the email and a password the first time; later a session of 15 minutes, `--stay` until logout) · `auth logout | status | password | forget` · `add NAME` with a **paste box** for the code (no echo, several lines, a pipe; a base32 secret or an otpauth address becomes a two-step key; `--kind totp|token|password|note`, `--description`, `--scan`, `--uri`, `--from-file`) · `edit NAME --name --description --kind --code` · `get NAME [--show|--copy]` · `code` · `list [--json]` · `remove` · `history` (time, action, key, program; never a code) · `export / import / sync` as in authj. The old words of authj (`scan`, `add-uri`, `now`, `passwd`, `authcli NAME`) still work. The vault of ~/.authj is copied to ~/.authcli the first time (the old stays). Supabase keeps the table `authj_vault` and GitHub the file `authj.vault`, so a copy that was synced before is found.
