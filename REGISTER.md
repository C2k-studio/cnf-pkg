# How to register a tool (and become a developer of ex)

> **Status:** the registration (applications, the rules, the review, the records in `registry.txt`) works today, done by the maintainer. The part of `ex` that reads the registry and checks the five things (`cnf install NAME` for a registered tool) is being written: until it is released the maintainer applies the same checks by hand and `ex` installs only the tools of this repository.

Registering is **applying to be a developer**: you tell us who you are (your GitHub name), what the tool does and what it touches, and the maintainer reads your code before anything is installed on anybody's phone. There are two ways to apply: **by e-mail** to the project mail address **aichao.cn.co@gmail.com** (write the name of the tool, the repository, the commit and two lines about it; the maintainer answers by mail and turns it into the same record), or **by git**: an issue with the form **Register a tool** (you may also write to the maintainer first and ask a question: open an issue with the label `question`).

`cnf install NAME` takes a tool from this repository first. If the name is not here, it looks in the **registry** (`registry.txt`): a list of tools that live in other people's repositories and that the maintainer has **read, built and pinned to one commit**. A repository that is not in the registry cannot be installed with `ex`.

## What you need
* A repository with the **Jex source** of the tool: `NAME.jex` at the root or in `src/` (more files are fine). A `LICENSE`, and a `README.md` that says what the tool does, how to use it with one example, and **every network call it makes and why**.
* **No compiled binary** in the repository, and **nothing that runs at install time**: `ex` never runs a script of your repository; it compiles the Jex source with `jexcmp` on the user's phone.
* No secret in any file. No call that is not the purpose of the tool (no tracking, no upload of the user's files).
* A name that is not a tool of this repository.

## The rules (read before you apply)
**Not allowed at all, unless the maintainer gave a written permission in the issue BEFORE you wrote it:**
* anything that **controls the machine**: remote control or a remote shell, a listener that accepts commands, keystroke or screen capture, reading other apps' data, changing the settings of the phone or of other tools, using root, starting itself in the background or at boot;
* anything **planted or hidden**: code that is encoded, packed or obfuscated, a program that downloads and runs other code (also `eval` of a text from the network), an updater of its own, a binary or a blob inside the source, a different behaviour on a certain date or user, a second hidden program started by this one;
* anything that **sends data out** that the user did not ask to send (the user's files, the contact list, the location, the device id), analytics, ads, a crypto miner;
* a tool that sends **many requests** to other people's servers (a flood, a scanner) or attacks: only passive reading is accepted.
A tool that has a good reason for one of these (a camera tool needs the camera; a network tool needs the network) **declares it in the form** and says why; the maintainer answers yes or no for that item. What is not declared is refused. Breaking a rule after registration makes the status `withdrawn`, and the developer may be refused later.

## How to ask
Open an issue with the form **Register a tool** (the repository, the commit, two lines about it). The maintainer reads the source, builds it, runs it, and answers in the issue.

## What the maintainer checks
1. It is Jex source only; the licence allows users to use it.
2. It builds with the current `jexcmp` with no warning that points to a memory error.
3. It does what the README says, and only that: the files it opens, the network calls it makes, what it writes.
4. The text of its messages follows `docs/STANDARD.md` (38 columns, one look) — a request for a change is not a refusal.
5. No secret, no code that hides what it does.

## The five things `ex` checks before it installs a registered tool
Every registered tool carries a line at the top of its main file, made when it is registered:
`// ex-registration: dev=DEVNAME item=NAME app=APPCODE key=PRIVATE-CODE`
1. **The developer's name** (`dev`): the same as in the registry line and as the owner of the repository.
2. **The name of the thing to install** (`item`): the same as the name the user typed and as the registry line.
3. **The app code** (`app`): a code that says the tool was made for this app (for exshell the code looks like `tf1245422ex`: digits and the letters `ex`); the registry says which codes are valid; a tool with another code is refused.
4. **The private code** (`key`): a random code made by the maintainer, **one code for one item**. The registry keeps only its hash (sha256). `ex` hashes the code of the header and compares: it must match the line of **this** item, it must not be on the line of another item (so nobody can copy a code to a second tool), and it must not be revoked. A changed, copied or missing code fails.
5. **The content**: the tarball of the registered commit has the sha256 that the registry holds (the pinned commit; nothing newer is taken).
All five must be right, or `ex` stops and says which one failed. (The code is an identity tag, not a secret that guards the user: the real guard is the pinned commit with its checksum and the reading of the code by the maintainer.)

## How the maintainer registers (two commands; the codes are made by the script)
1. `sh maintainer/ex-register.sh issue NAME DEV "description"`: makes the random private code and the app code from `/dev/urandom` (nobody has to think of them), writes a `pending` line in `registry.txt` (only the **hash** of the private code) and prints the header line `// ex-registration: ...`.
2. The developer puts that line in the first 5 lines of `NAME.jex` and makes a commit.
3. `sh maintainer/ex-register.sh pin NAME OWNER/REPO COMMIT`: downloads the tarball of that commit, reads the header and checks the four header checks against the pending line (dev, item, app code, private code and that the code is on no other line), and writes the pinned commit with the sha256 of the tarball: the line becomes `ok`.

## What happens then
The maintainer adds one line to `registry.txt`:
`NAME | owner/repo | one-line description | commit sha | sha256 of the tarball of that commit | dev | app code | sha256 of the private code | date | status`
The users get **exactly that commit**. If you change your code, open a new issue with the new commit: an update line replaces the old one. If a problem is found later the status becomes `withdrawn`: `cnf list` warns and `cnf update` offers to remove the tool.

## What `ex` shows the user
`cnf search WORD` and `cnf list` mark such a tool "(registered: owner/repo)". Before installing, `ex` shows the file list, the size and the first lines of the main file, and asks `[y/n]`.
