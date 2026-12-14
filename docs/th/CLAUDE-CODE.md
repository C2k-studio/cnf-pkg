# Claude Code ใน exshell (ไม่ต้องใช้ proot)

Claude Code เป็นโปรแกรมของ Anthropic ใช้ใน exshell ได้ด้วยแพ็กเกจของ `ex` ต้องมีบัญชีหรือ API key ของ Anthropic เอง

## มาจากไหน อยู่ที่ไหน ใช้ทำอะไร
| | |
|---|---|
| มาจาก | **Anthropic** (ไม่ใช่ส่วนหนึ่งของ exshell หรือ cnf-pkg ใช้ตามเงื่อนไขของเขาและบัญชีของคุณเอง) ติดตั้งผ่าน npm: `@anthropic-ai/claude-code@2.1.112` |
| ตัวโปรแกรม | `$PREFIX/lib/node_modules/@anthropic-ai/claude-code/` (คำสั่ง `claude`) |
| การตั้งค่าและประวัติ | `~/.claude/` (อย่าแชร์ให้ใคร) |
| จุดประสงค์ | เขียน สร้าง และแก้โปรแกรมบนมือถือได้เลย และเรียนรู้ไปด้วย |

### บอกให้ Claude รู้ว่าอยู่ที่ไหน
Claude Code จะอ่าน `~/.claude/CLAUDE.md` ทุกครั้งที่เริ่ม ไฟล์นี้อธิบาย exshell ให้มันรู้ (ที่มา โฟลเดอร์ shell เครื่องมือ จุดประสงค์):
```
mkdir -p ~/.claude
cgate -o ~/.claude/CLAUDE.md https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/docs/claude/CLAUDE.md
```
(ถ้ายังไม่มี `cgate` ให้ `cnf install cgate` ถ้ามีไฟล์นี้อยู่แล้ว คำสั่งจะเขียนทับ ให้สำรองก่อน) ดูข้อความ: [claude/CLAUDE.md](../claude/CLAUDE.md) (ภาษาอังกฤษ)

## ติดตั้ง (ครั้งเดียว)
```
cnf update                      # ต้องได้ jsh 0.16.2 และ ex 0.16.2 ขึ้นไป
cnf install nodejs              # node และ npm
cnf install bash                # Claude Code ต้องมี bash หรือ zsh (ใช้ jsh แทนไม่ได้)
mkdir -p $PREFIX/tmp
npm install -g @anthropic-ai/claude-code@2.1.112
```
ถ้าติดตั้ง `nodejs` ไว้ก่อน `ex` 0.16.2 ต้องติดตั้งใหม่: `cnf update` หรือ `cnf unstall nodejs` แล้ว `cnf install nodejs`
(`ex` รุ่นเก่าตัดชื่อไฟล์ยาว ทำให้ npm ขึ้น `Cannot find module 'npm-bundled'`)

## ตั้งค่า
ใส่บรรทัดเหล่านี้ใน `~/.jshrc` (`nano ~/.jshrc`) แล้วพิมพ์ `cnf restart`:
```
export TMPDIR=$PREFIX/tmp
export CLAUDE_CODE_TMPDIR=$PREFIX/tmp
export SHELL=$PREFIX/bin/bash
export CLAUDE_CODE_SHELL=$PREFIX/bin/bash
export DISABLE_AUTOUPDATER=1
export TERM_PROGRAM=contour
```
| บรรทัด | ใช้ทำอะไร |
|---|---|
| `TMPDIR`, `CLAUDE_CODE_TMPDIR` | Android ไม่มี `/tmp` และ Claude Code อ่าน `CLAUDE_CODE_TMPDIR` ก่อน จึงไม่ต้องใช้ proot |
| `SHELL`, `CLAUDE_CODE_SHELL` | shell ที่ Claude Code ใช้รันคำสั่ง |
| `TERM_PROGRAM=contour` | กันจอกระพริบ: Claude Code ส่งภาพทีละเฟรมเฉพาะจอที่มันรู้จักชื่อ ส่วน exshell 0.1.111 ขึ้นไปรองรับแล้ว |
| `DISABLE_AUTOUPDATER` | รุ่นใหม่กว่านี้รันบน Android ไม่ได้ ถ้าอัปเดตเองจะพัง |

## เปิดใช้
```
claude
```
ครั้งแรกจะให้ล็อกอิน ให้ล็อกอินในหน้าจอของ `claude` (ไม่ใช่ `claude auth login` ซึ่งไม่มีช่องใส่โค้ด): เปิดลิงก์ในเบราว์เซอร์
แล้ววางโค้ดที่หน้าเว็บให้ ที่ช่อง `Paste code here if prompted >` (ช่องจะขึ้นหลังรอสักครู่)
 ส่วน `jsh` หา `node` ให้เอง (ไฟล์โปรแกรมขึ้นต้นด้วย `#!/usr/bin/env node`)

## ทำไมต้องรุ่น 2.1.112
ตั้งแต่ 2.1.113 Claude Code เป็นโปรแกรมสำเร็จรูปของ Linux (glibc หรือ musl), macOS และ Windows ไม่มีของ Android และ `npm` จะปฏิเสธ
(`Native binaries for linux-arm64-android are not available`) รุ่น 2.1.112 เป็นรุ่นสุดท้ายที่เป็น JavaScript ล้วน จึงรันบน `node` ได้
รุ่นใหม่กว่านี้รันบน Android ได้ต่อเมื่อมีชั้นที่ช่วยเปิดโปรแกรม Linux (ใน Termux แพ็กเกจของชุมชนบางตัวใช้ `glibc-runner`) **exshell ยังไม่มีชั้นนี้**
ข้อเสียคือจะไม่ได้ของใหม่และการแก้บั๊กของรุ่นหลัง

## เมื่อมีปัญหา
| ข้อความ | วิธีแก้ |
|---|---|
| `claude: command not found` | `cnf update` (ให้ได้ jsh 0.16.2) หรือ `node $PREFIX/lib/node_modules/@anthropic-ai/claude-code/cli.js` |
| `No suitable shell found` | `cnf install bash` และใส่ 2 บรรทัดเรื่อง shell ข้างบน |
| ค้นหาไฟล์ไม่ได้ | `export USE_BUILTIN_RIPGREP=0` (ตัวที่มากับแพ็กเกจเป็นของ Linux ทั่วไป) แล้วต้องมี `rg` ของระบบ |
| `unable to get local issuer certificate` | `export SSL_CERT_FILE=$PREFIX/etc/tls/cert.pem` (ปกติ jsh ตั้งให้) |
| error เรื่อง `/tmp` | ตรวจ 2 บรรทัดเรื่องโฟลเดอร์ชั่วคราว: `echo $CLAUDE_CODE_TMPDIR` |

## ใช้ใน Termux
ตัวแปรเดียวกันใช้แทน proot ได้: `export CLAUDE_CODE_TMPDIR=$PREFIX/tmp`

## สิ่งที่ตรวจแล้ว (2026-12-01)
ตรวจแล้ว: npm ติดตั้ง 2.1.112 ได้ และ `claude --version` รันผ่าน `jsh`; แพ็กเกจ `bash` ติดตั้งและรันได้
**ยังไม่ได้ตรวจ:** การล็อกอินและใช้งานจริงในแอพ และการค้นหาไฟล์

---
ติดปัญหา: **jaomiwai@gmail.com** หรือ **xinhe1212@gmail.com** ([ควรส่งอะไร](ERRORS.md#แจ้งปัญหา))
