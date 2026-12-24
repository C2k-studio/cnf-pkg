# OAuth2 for mailcli (Gmail and Outlook)

Gmail does not take your password for a program any more. There are two ways: an **app password** (simple) or **OAuth2** (no password at all; mailcli keeps a token that you can take back).

## 1. An app password (the easy way)
1. Turn on 2-step verification in your Google account.
2. Google account > Security > App passwords: make one for "mail".
3. `mailcli account add you@gmail.com --pass-cmd "cat ~/.mailcli-pass"` (the file is yours: mode 600) or leave `--pass-cmd` out: mailcli asks for the password each time and does not show it or keep it.

## 2. OAuth2 (the code flow with PKCE)
You need a **client ID** of your own (a few minutes, once; Google gives no shared one for programs like this):
1. https://console.cloud.google.com > a project > APIs and services > OAuth consent screen: type External, add yourself as a test user.
2. Credentials > Create credentials > OAuth client ID > **Desktop app**. Copy the client ID and the client secret.
3. Enable the "Gmail API" is not needed (IMAP and SMTP are used), but the scope `https://mail.google.com/` is asked.
4. Log in:
```
mailcli auth login you@gmail.com --oauth --client-id ID --client-secret SECRET
```
mailcli prints an address (and opens it with `termux-open-url` on a phone). Say yes in the browser; the browser goes back to `http://127.0.0.1:PORT/cb`, where mailcli waits, and the page says it is done. When the browser is on **another** machine use `--paste`: after yes the page does not load: paste its address into mailcli.
5. `mailcli sync` and `mailcli send` now log in with XOAUTH2. The access token lives an hour; mailcli asks for a new one from the refresh token by itself.

The token is in `~/.mailcli/oauth/NAME` (mode 0600): whoever reads it can read your mail; remove the access any time at https://myaccount.google.com/permissions and with `mailcli auth logout NAME`.

## Outlook / Hotmail
The same command with an address of outlook.com, hotmail.com or live.com: the endpoints and the scopes of Microsoft are used (an app of your own in Azure, type "Mobile and desktop", redirect `http://127.0.0.1`). Not tested against the real service.

## For your own server or a test
`MAILCLI_OAUTH_AUTH_URL`, `MAILCLI_OAUTH_TOKEN_URL` give the endpoints; `MAILCLI_TLS=tls|starttls|none` fixes the security of IMAP and SMTP whatever the port.
