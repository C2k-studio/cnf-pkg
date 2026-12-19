# bash: GNU bash of its authors (GPL-3.0-or-later), built here. Programs that want a POSIX shell (Claude Code, build scripts) need it;
# the shell of cmf stays jsh. readline and the termcap of the source are used, so it needs nothing but the system's libc.
# needs: clang make python
# test: bash --version
# upstream: html-link https://ftp.gnu.org/gnu/bash/ bash-(5\.[0-9.]+)\.tar\.gz
NAME=bash; VER=5.3
. "$(dirname "$0")/lib.sh"
: > "$DIST/$NAME.source"
cd "$W"; fetch "https://ftp.gnu.org/gnu/bash/bash-$VER.tar.gz" src.tgz; untgz src.tgz; cd bash-$VER
chmod +x configure support/* 2>/dev/null || true
mkdir -p "$W/tmpdir"
./configure --prefix=/usr --without-bash-malloc --disable-nls CC="$W/bin/clang" CFLAGS="-O2 -std=gnu17 -Wno-implicit-function-declaration" bash_cv_termcap_lib=gnutermcap bash_cv_getcwd_malloc=yes bash_cv_func_sigsetjmp=present bash_cv_job_control_missing=present bash_cv_sys_named_pipes=present ac_cv_func_getwd=no ac_cv_func_getgrent=no >"$W/configure.log" 2>&1 || { tail -15 "$W/configure.log"; echo "workdir $W"; exit 1; }
sed -i "s|^#define HAVE_GETPWENT 1|/* #undef HAVE_GETPWENT */|" config.h        # Android has no list of users
make -j$JOBS >"$W/make.log" 2>&1 || { /data/data/com.termux/files/usr/bin/grep -m5 -B3 "error:" "$W/make.log"; echo "workdir $W"; exit 1; }
mkdir -p "$W/tree/usr/bin" "$W/tree/usr/share/doc/bash"
cp bash "$W/tree/usr/bin/bash"
cp COPYING "$W/tree/usr/share/doc/bash/copyright"
python3 -I "$HERE/../repack_tree.py" "$NAME" "$VER" "$DIST" pkg-"$NAME" libiconv "$W/tree"
cp bash "$DIST/bash.built"
rm -rf "$W"
