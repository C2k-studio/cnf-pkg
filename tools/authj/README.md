# authj: one-time codes for two-step logins

`authj` makes the 6-digit codes of the apps like Google Authenticator (TOTP, RFC 6238): the code that GitHub, GitLab and many sites ask for when you log in (also for `git push` with a token and two-step login). It works without a network, writes the codes in the terminal, and keeps the secrets in a file that can be locked with a passphrase. Written in Jex (SHA-1, HMAC-SHA1/256/512, base32 and PBKDF2 are in the program).

## Commands
```
authj add github JBSWY3DPEHPK3PXP        keep an account (the secret is the text the site shows next to the QR code)
authj add-uri 'otpauth://totp/GitHub:me?secret=JBSWY3DPEHPK3PXP&issuer=GitHub'    the same from the text of a QR code
authj scan screenshot.png                 read the QR code of the site from a picture and keep the account (PNG or JPEG)
authj code github                        the code now:   123456  17s  github     (17 s is how long it is good)
authj code                               the codes of all accounts
authj github                             a short way (a part of the name is enough)
authj list                               the accounts and their settings
authj remove github
authj code github --raw                 only the digits (for scripts and other programs: CODE=$(authj code github --raw))
authj now JBSWY3DPEHPK3PXP               a code at once, nothing is kept
authj passwd                             set, change or remove the passphrase of the file (empty = no lock)
authj sync setup github me/authj-vault   a locked copy in a PRIVATE repository (the token is asked once: authj keeps it locked)
authj sync                               what is in GitHub comes in, what is only here goes up (on every device with the same passphrase)
authj export file.vault | import file.vault   the locked vault as a file (send it with  cnf share file.vault ), and back
options of add / now:  --digits 6..10   --period 30   --algo sha1|sha256|sha512
```
* The accounts are in `~/.authj/vault` (mode 600; `AUTHJ_DIR` changes the folder). **Lock it with `authj passwd`**: then the whole file is locked with a key from the passphrase (PBKDF2-HMAC-SHA256, 50 000 rounds; HMAC-SHA256 in counter mode as the cipher; an HMAC over everything, so a wrong passphrase or a changed file is refused). The passphrase is asked without an echo, or comes from `AUTHJ_PASS` (so that a script you trust can use a locked vault; any program that can read your environment can then read it too).
* The codes are the same as the apps give for the same secret (checked with the whole table of RFC 6238 for SHA-1, SHA-256 and SHA-512, and against Python for other secrets). The clock of the device must be right.
* It is **not** a hardware key: anyone who can read the vault and knows the passphrase (or runs the program while you are logged in) can make your codes. Keep recovery codes of your sites in a safe place.
* A QR code: take a screenshot or a photo of it and `authj scan PICTURE` (or type the secret the site shows as text, or paste the `otpauth://` text).

```
sh build.sh      # needs jexcmp 1.2.2.0 or newer (JCMP=path chooses the compiler)
sh test.sh       # needs python3
```

**Licence:** Mozilla Public License 2.0 (`LICENSE` in this folder).

## Moving to another phone: sync
1. Lock the vault: `authj passwd` (sync and export refuse an unlocked vault).
2. Make a **private** repository on GitHub (for example `authj-vault`) and a token that can read and write its contents.
3. `authj sync setup github YOU/authj-vault`, then `authj sync`. Only the **locked** file goes up: the names and the secrets are not in the clear; a wrong guess of the passphrase cannot be tried offline faster than 50 000 rounds each.
4. On the new phone: `authj sync setup github YOU/authj-vault`, give the **same passphrase**, then `authj sync`: the accounts come.
Gmail or another place: `authj export file.vault`, then `cnf share file.vault` and choose Gmail or Drive; on the other phone `authj import file.vault`.
**Keep the recovery codes of GitHub (and of Gmail) somewhere else too**: if the codes of GitHub are only in the vault that is in GitHub, losing the phone locks you out of both.

## Install
```
cnf install authj
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s authj     # with curl 
```
In jsh: `cnf install authj`. Both check the SHA-256 of the file before anything is installed. Update later with the same command.

## A short lesson
1. On the site (GitHub: Settings, Password and authentication, Two-factor, set up an authenticator app) choose "enter this text code" and copy the secret.
2. `authj add github THE-SECRET` shows the first code: type it on the site to finish.
3. Every login: `authj github` gives the code (a new one every 30 seconds).
4. Lock the file: `authj passwd`. Write the recovery codes of the site down.


## Sync with Supabase (the keys up to your own project)
`authj sync help supabase` prints the SQL (a table `authj_vault` with row level security) and the steps: run the SQL in the SQL editor of the project; add a user (email + password) in Authentication; copy the Project URL and the anon public key (Settings > API); `authj sync setup supabase https://YOURPROJECT.supabase.co` (it asks the key, the email, the password); then `authj sync`. What Supabase holds is the locked vault only.
