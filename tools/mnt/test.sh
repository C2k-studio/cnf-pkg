#!/bin/sh
# mnt test: a hand-written mounts file (the fstab form of proc(5)) with a nested mount, a name with a space (\040) and a mount over a mount; the expected lines are worked out by hand.
set -eu
cd "$(dirname "$0")"
sh build.sh >/dev/null
M="$PWD/_out/mnt"
[ "$("$M" --version)" = "mnt $(cat VERSION)" ] || { echo "mnt test: --version"; exit 1; }
"$M" --help > /dev/null || { echo "mnt test: --help"; exit 1; }
[ "$("$M" --help | awk 'length > 38' | wc -l | tr -d ' ')" = 0 ] || { echo "mnt test: a help line is longer than 38 columns"; exit 1; }
"$M" --words | head -1 | grep -q "^# mnt $(cat VERSION)$" || { echo "mnt test: --words: the first line"; exit 1; }
for bad in "--nope" "-t" "a b"; do
  rc=0; "$M" $bad >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || { echo "mnt test: [$bad] must exit 2, got $rc"; exit 1; }
done
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
cat > "$T/mounts" <<'EOF'
/dev/root / ext4 rw,relatime 0 0
proc /proc proc rw,nosuid 0 0
/dev/sda2 /home ext4 rw 0 0
/dev/sdb1 /home/me/usb\040stick vfat rw,uid=1000 0 0
tmpfs /tmp tmpfs rw,size=1k 0 0
tmpfs /home/me/usb\040stick tmpfs ro 0 0
EOF
rc=0; "$M" -f "$T/nosuchfile" >/dev/null 2>&1 || rc=$?; [ "$rc" = 1 ] || { echo "mnt test: a missing file must exit 1, got $rc"; exit 1; }
[ "$("$M" -f "$T/mounts" -r | sed -n 4p)" = "$(printf '/home/me/usb stick\t/dev/sdb1\tvfat\trw,uid=1000')" ] || { echo "mnt test: the \\040 name or the raw line"; exit 1; }
[ "$("$M" -f "$T/mounts" -r | wc -l | tr -d ' ')" = 6 ] || { echo "mnt test: six mounts"; exit 1; }
[ "$("$M" -f "$T/mounts" | head -1 | awk '{print $1, $2, $3, $4}')" = "TARGET SOURCE FSTYPE OPTIONS" ] || { echo "mnt test: the header"; exit 1; }
[ "$("$M" -f "$T/mounts" -t tmpfs -r | wc -l | tr -d ' ')" = 2 ] || { echo "mnt test: -t tmpfs gives two"; exit 1; }
rc=0; "$M" -f "$T/mounts" -t nosuchtype >/dev/null 2>&1 || rc=$?; [ "$rc" = 1 ] || { echo "mnt test: no mount of a type must exit 1, got $rc"; exit 1; }
# the mount that holds a path: the longest target that is a parent; the later of two on the same target wins (a mount over a mount)
[ "$("$M" -f "$T/mounts" -r /home/you/file)" = "$(printf '/home\t/dev/sda2\text4\trw')" ] || { echo "mnt test: /home/you/file is in /home"; exit 1; }
[ "$("$M" -f "$T/mounts" -r '/home/me/usb stick/x/../y')" = "$(printf '/home/me/usb stick\ttmpfs\ttmpfs\tro')" ] || { echo "mnt test: the path with .. and a space, over a mount"; exit 1; }
[ "$("$M" -f "$T/mounts" -r /homework)" = "$(printf '/\t/dev/root\text4\trw,relatime')" ] || { echo "mnt test: /homework is not in /home"; exit 1; }
[ "$("$M" -f "$T/mounts" -r /tmp)" = "$(printf '/tmp\ttmpfs\ttmpfs\trw,size=1k')" ] || { echo "mnt test: /tmp is a mount"; exit 1; }
"$M" > /dev/null || { echo "mnt test: the real /proc/mounts must be read"; exit 1; }
echo "mnt test: ok"
