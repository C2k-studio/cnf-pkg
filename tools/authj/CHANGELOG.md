# authj changelog

## 0.4.10
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.4.9
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.4.8
* **Added: `authj completion bash|zsh`**: the script that completes the commands and flags of `authj` from `authj --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).

## 0.4.7
* **Changed: the lines of `authj --help` are at most 38 columns** (docs/CLI-STANDARD.md, Screen): the long lines of the help text were broken at a word, a description after a label goes on the next line. Only the text of the help changed.

## Unreleased
* The pictures are read with the libraries `<jpeg>` and `<qr>` of Jcmp-libs (no local copies).

## 0.4.6
* Built again with the libraries that were fixed (see the CHANGELOG of the library).

## 0.4.5
* **Added: `authj sync setup supabase URL`** — the locked vault (AUTHJ1: your passphrase never leaves the phone) in ONE row of your own Supabase project, with row level security: only the user who is logged in (an email and a password made in Supabase Authentication) can read or write his row. `authj sync` works as with GitHub (what is there comes in, what is only here goes up, two devices meet); `authj sync help supabase` prints the SQL and the five steps. The anon key, the email and the password are asked once and kept locked with your passphrase; an address that is not https (except 127.0.0.1) is refused. Tests with a pretend Supabase (`fake_supabase.py`): login, a wrong password, two devices, another user does not see the row, nothing in the clear.

## 0.4.4
* The standard of the command line (docs: CLI-STANDARD): `--words` and a USAGE page.

## 0.4.3 (2026-12-15)
* **Added: `authj --words`** (design 46: the commands, their operands and the flags, one on a line).

## 0.4.2 (2026-12-13)
* **Added:** a wrong option or command is marked with `^`, the word that was meant is named and the valid words are listed (exit 2); help pages where the tool has commands (docs/CLI-STANDARD.md).

## 0.4.1
* **Changed:** the keyboard key by key (raw mode) is `Term::raw_on` / `raw_keys` / `raw_full` / `raw_off` of the library, not a copy of the termios code.
* **Changed:** system calls are made by name (`Sys::tty_get`, `Sys::read_at` ...) instead of by number.
* **Changed:** the old `str(x)` is `stg(x)` in the source (`str` stops working in jexcmp 1.2.42.0).

## 0.4.0
* **Added:** sync of the accounts: `authj sync setup github USER/REPO` and `authj sync` keep a copy of the locked vault in a **private** repository of GitHub (a public one is refused; the token is kept locked with your passphrase; two devices with the same passphrase get each other's accounts; the same name with another secret is kept as `NAME (imported)`). `authj sync off` forgets the setup.
* **Added:** `authj export FILE` and `authj import FILE`: the locked vault as a file, to send where you like (`ex share FILE`: Gmail, Drive ...) and back. An unlocked vault is never exported or synced (`authj passwd` first).

## 0.3.0
* **Added:** `authj scan PICTURE`: reads the QR code of a site from a PNG or JPEG picture (a screenshot, a photo) and keeps the account; the library `qr` and a JPEG reader are in the program.
* **Fixed:** none.

## 0.2.0
* **Added:** `--raw`: only the digits of the code (one for each line), so that a script or another program can ask `authj code github --raw`; with `AUTHJ_PASS` a locked vault opens without a question.
* **Fixed:** none.

## 0.1.0
* **Added:** `add`, `add-uri` (the `otpauth://` text), `code`, `list`, `remove`, `now`, `passwd`; TOTP with SHA-1, SHA-256 and SHA-512, 6 to 10 digits, any period; a vault in `~/.authj/vault` (mode 600) that can be locked with a passphrase (PBKDF2-HMAC-SHA256, HMAC counter-mode cipher, HMAC over the whole file).
* **Fixed:** none (first release). Not yet: reading a QR picture.
