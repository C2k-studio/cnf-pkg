# How to build a package (a lesson)

A package is a program that is **built on your phone from the source of its authors**. `cnf` does it for you:

```
cnf install nginx        # no ready package? it asks y/n, then builds
cnf build lua            # build on purpose
```

This lesson shows what happens, and how to write a **recipe** for a program that has none. We use `lua` as the example (it is small).

## 1. What `cnf build NAME` does

1. It fetches the recipe `pkg/recipes/NAME.sh` (and `lib.sh`, `repack_tree.py`) from the repository of the tools.
2. It reads the line `# needs: clang make python` and installs what is missing (ready packages).
3. It runs the recipe with `PREFIX` set to **the prefix of this phone** (the app keeps its files in its own folder; a program such as a web server keeps the paths of the place where it was built, so it must be built where it will live).
4. The recipe fetches the source of the authors (https only, and it keeps it in `~/.cache/cnf-src`: the second build does not download again), builds it, and packs an archive.
5. `cnf` unpacks the archive like any package (it is recorded: `cnf unstall NAME` takes it away), then runs the line `# test: COMMAND`. If the test fails the program is taken away again.

What is automatic (you do not write it): the number of jobs follows the cores of the phone (`make -j$JOBS`); the logs of a failed build are kept in `~/usr/var/log/cnf-build/NAME/` (`cnf report` helps you tell us); the work folder is always cleaned.

## 2. The parts of a recipe

```sh
# lua: the Lua language of its authors (MIT), built here from the source
# needs: clang make python          <- ready packages the build needs (cnf installs them)
# test: lua -v                      <- a command that must work after the install
# upstream: html-link https://www.lua.org/ftp/ lua-([0-9.]+)\.tar\.gz     <- how the daily check finds a newer version
NAME=lua; VER=5.4.7
. "$(dirname "$0")/lib.sh"          # the helpers: fetch, untgz, $W (a work folder), $JOBS, the compiler
: > "$DIST/$NAME.source"
cd "$W"; fetch "https://www.lua.org/ftp/lua-$VER.tar.gz" src.tgz; untgz src.tgz; cd lua-$VER
make -j$JOBS generic CC="$W/bin/clang" MYCFLAGS="-O2 -DLUA_USE_POSIX -DLUA_USE_DLOPEN" MYLIBS="-ldl -lm" >"$W/make.log" 2>&1 || { tail -12 "$W/make.log"; exit 1; }
mkdir -p "$W/tree/usr/bin"
cp src/lua src/luac "$W/tree/usr/bin/"
python3 -I "$HERE/../repack_tree.py" "$NAME" "$VER" "$DIST" pkg-"$NAME" - "$W/tree"
rm -rf "$W"
```

* **The tree.** Everything that must be installed is copied under `$W/tree/usr/...` (`usr/bin` for programs, `usr/lib`, `usr/share/doc/NAME/copyright`). `repack_tree.py` packs it. An archive keeps **no empty folder**: put a file `.keep` in a folder that must exist (nginx needs `var/log/nginx`).
* **The compiler.** Always `CC="$W/bin/clang"` (a small wrapper that gives clang its library folder).
* **A failure.** `|| { tail -12 "$W/make.log"; exit 1; }` shows the end of the log and stops; the full log is kept by `cnf`.
* **The prefix.** If a program bakes paths in, use `P=${PREFIX:-$(dirname "$(dirname "$(command -v clang)")")}` and give `$P` to `configure` (see `nginx.sh`).

## 3. Write one, step by step

1. Build it by hand first in a folder: `cd /tmp; curl -LO URL; tar xzf ...; ./configure; make`. Note every flag that you needed.
2. Copy `lua.sh` to `NAME.sh`; change the name, the version, the address, the flags.
3. Run it alone: `sh pkg/recipes/NAME.sh /sdcard/dist`. It makes `/sdcard/dist/NAME-VERSION-aarch64.tar.gz` and `index-NAME.json`. Unpack it into a test folder and run the program.
4. A build error? Read `$W/make.log`. Typical fixes on Android: a library is missing (`-lcrypt`, `-ldl`, `-lm`: add to the link flags), a header check that the Android headers fail (nginx: a line of `#if` is switched off with `sed`), a program that wants `/bin/sh` or `/usr/bin/env` (the app has none: `termux-exec` or a `sed` of the first line).
5. Add `# needs:` and `# test:`. Add the line `# upstream:` if the authors publish releases.
6. Test the whole way: `JCMPTOOLS_RAW=http://127.0.0.1:PORT cnf build NAME` against a local server (`python3 -m http.server` in the repository) with `JC_PKG_ROOT` pointing at a test folder.
7. Commit `pkg/recipes/NAME.sh` and push; now `cnf install NAME` builds it for everybody.

## 4. When it does not work

* `cnf build NAME` says what failed and where the log is. Send it: `cnf report`.
* "this needs a library": add it to `# needs:` (the packages that exist: `cnf search WORD`).
* A very big program (Go, Java, ffmpeg) needs a bootstrap compiler or hours of work: a recipe may fetch the **ready build of its authors** instead (as `rust.sh` does for Rust), when they publish one for aarch64.
