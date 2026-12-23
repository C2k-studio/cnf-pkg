# install changelog

## 0.1.1
- install.jex copy_one: the file is made with Sys::open (create, O_EXCL after the old file is removed, mode 600) and gets its final mode after the bytes are written; before: Fs::write_bytes with the default mode, so a secret copied with -m 600 could be read by others for a moment and a link put in its place was followed.

## 0.1.0
- New tool (install.jex: copy_one, make_dirs, mode_of, main). Missing operand and a bad mode exit 1 like GNU; an unknown option exits 2 (CLI standard).
