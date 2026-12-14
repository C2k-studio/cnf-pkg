# การติดตั้ง

สำหรับมือถือ Android ที่ใช้ชิป ARM64 · [English](../INSTALL.md)

## 1. แอป exshell
1. เปิด [หน้า release ของ exshell](https://github.com/C2k-studio/CMF-repo/releases) เลือกรุ่นล่าสุด แล้วดาวน์โหลด `exshell.apk`
2. เปิดไฟล์ ถ้า Android ถามเรื่องติดตั้งจากแหล่งนี้ ให้กดอนุญาต
3. เปิด exshell จะอยู่ในเชลล์ (`f:/>` คือโฟลเดอร์บ้าน)

## 2. คำสั่งแรก
```
cnf doctor              # อะไรพร้อมแล้ว อะไรต้องทำ
cnf install jexcmp      # ภาษา: คอมไพเลอร์, jex และไลบรารี
cnf tools               # มีอะไรอีก
cnf install ชื่อ          # เครื่องมือหรือโปรแกรม (git, python, nodejs, bash ...)
jex install ชื่อ         # ไลบรารีของภาษา (jex list ดูรายชื่อ)
```
## 3. อัปเดตให้ใหม่เสมอ
```
cnf update -n           # ดูอย่างเดียว
cnf update              # เครื่องมือ โปรแกรม และแอป
cnf app update          # เฉพาะแอป
```
`cnf unstall ชื่อ` ถอนออก คำสั่ง `install`, `update`, `unstall` จะถาม y/n ก่อน (`-y` ไม่ถาม)

## ถ้าไม่ใช้แอป (Termux หรือเครื่อง Linux ARM64)
```
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s -- jexcmp
```
ใส่ชื่อเครื่องมือที่ต้องการหลัง `--` ถ้าไม่ใส่จะมีเมนูให้เลือก ไฟล์ทุกไฟล์ตรวจด้วย SHA-256

ติดปัญหา: [ERRORS.md](ERRORS.md)
