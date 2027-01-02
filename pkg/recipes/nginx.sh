# nginx: the web server of its authors (BSD-2-Clause), built here from the source. The paths of the machine are baked in at build time, so this recipe is meant to run
# on the phone that will use it (cnf build nginx); the prefix is the one of the compiler that builds it.
# needs: clang make zlib pcre2 openssl libcrypt python
# test: nginx -v
# upstream: html-link https://nginx.org/download/ nginx-([0-9.]+)\.tar\.gz
NAME=nginx; VER=1.31.11
. "$(dirname "$0")/lib.sh"
: > "$DIST/$NAME.source"
P=${PREFIX:-$(dirname "$(dirname "$(command -v clang)")")}
cd "$W"; fetch "https://nginx.org/download/nginx-$VER.tar.gz" src.tgz; untgz src.tgz; cd nginx-$VER
# the Android headers write EPOLLIN as ( __poll_t) 0x1: a cast cannot be in an #if, so the two checks of the epoll module are switched off (they only test that two constants equal each other)
sed -i 's/^#if (NGX_READ_EVENT != EPOLLIN|EPOLLRDHUP)/#if 0/; s/^#if (NGX_WRITE_EVENT != EPOLLOUT)/#if 0/' src/event/modules/ngx_epoll_module.c
OPENSSL=""; [ -f "$P/include/openssl/ssl.h" ] && OPENSSL="--with-http_ssl_module"
./configure --prefix="$P" --sbin-path="$P/bin/nginx" --conf-path="$P/etc/nginx/nginx.conf" \
  --error-log-path="$P/var/log/nginx/error.log" --http-log-path="$P/var/log/nginx/access.log" \
  --pid-path="$P/var/run/nginx.pid" --lock-path="$P/var/run/nginx.lock" \
  --http-client-body-temp-path="$P/var/lib/nginx/body" --http-proxy-temp-path="$P/var/lib/nginx/proxy" \
  --http-fastcgi-temp-path="$P/var/lib/nginx/fastcgi" --http-uwsgi-temp-path="$P/var/lib/nginx/uwsgi" --http-scgi-temp-path="$P/var/lib/nginx/scgi" \
  --with-cc="$W/bin/clang" --with-cc-opt="-O2 -I$P/include" --with-ld-opt="-L$P/lib -Wl,-rpath,$P/lib -lcrypt" \
  $OPENSSL --with-http_gzip_static_module --with-http_stub_status_module --with-http_realip_module >"$W/configure.log" 2>&1 || { tail -12 "$W/configure.log"; exit 1; }
make -j$JOBS >"$W/make.log" 2>&1 || { tail -12 "$W/make.log"; exit 1; }
make install DESTDIR="$W/tree" >"$W/install.log" 2>&1 || { tail -8 "$W/install.log"; exit 1; }
mv "$W/tree$P" "$W/tree/usr"
mkdir -p "$W/tree/usr/share/doc/nginx" "$W/tree/usr/var/log/nginx" "$W/tree/usr/var/lib/nginx" "$W/tree/usr/var/run"
for d in var/log/nginx var/lib/nginx var/run; do : > "$W/tree/usr/$d/.keep"; done          # an archive keeps no empty folder: nginx needs these to be there
cp LICENSE "$W/tree/usr/share/doc/nginx/copyright"
python3 -I "$HERE/../repack_tree.py" "$NAME" "$VER" "$DIST" pkg-"$NAME" - "$W/tree"
rm -rf "$W"
