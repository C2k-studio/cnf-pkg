# authcli

Your keys, tokens and two-step codes in one locked vault (was **authj**). A CLI in the style of `gh`:

```
authcli auth login            # first time: name, email, a password; later: opens a session (15 min)
authcli add NAME              # a paste box takes the code (a token, a secret, a note; a base32 secret is a two-step key)
authcli edit NAME --name N --description "text"
authcli get NAME --copy       # to the clipboard of the app cmf; in a script:  TOKEN=$(authcli get NAME)
authcli code [NAME]           # the six digits of a two-step key
authcli list [--json]    authcli remove NAME    authcli history [-n N]
authcli auth forget           # the way out of a lost password (the keys are gone)
authcli sync setup github|supabase ...     authcli export FILE | import FILE
```

The vault is `~/.authcli/vault` (the vault of `~/.authj` is copied the first time). The history has no code in it. The help pages never open the vault. `authcli help COMMAND`, `authcli --words`.

## The shared project (nothing to set up)
`authcli auth login`, then `authcli sync setup supabase --shared` (an email and a password of your own for the shared project; a new user is made when it is not known), then `authcli sync`. Only the locked text goes up: the person who keeps the shared project cannot read it. Keep a copy too (`authcli export FILE`): if the project is closed, what is in it goes with it.

## Supabase (a locked copy in your own project)
1. `authcli sync help supabase` shows the SQL in a box: press `c` and it is in the clipboard (the app cmf, or a terminal that knows OSC 52); paste it in the SQL editor of the project and run it (one table, one row for each user, row level security). `--copy` copies without asking.
2. Settings > API: the Project URL and the anon key. `export AUTHCLI_SUPABASE_URL=https://YOURPROJECT.supabase.co` once, if you like.
3. `authcli auth password` (lock the vault), then `authcli sync setup supabase --signup` (it asks the key, an email and a password; `--signup` makes the user for you).
4. `authcli sync test` shows which step is wrong, if one is; `authcli sync` brings in what is there and sends what is only here. Only the locked text goes up; the passphrase stays on the device.

License: MPL-2.0.

## Install
```
cnf install authcli
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s authcli     # with curl
```

## A short lesson
1. `authcli --help` shows every word of the tool.
2. `authcli --version` prints the version.
3. `authcli --words` lists the words for completion.
