#!/bin/sh
# vaken: the readers (OBJ, STL text and binary, PLY text and binary) tell what they read; a pretend cmf (fake_app.py) takes the pictures
set -eu
cd "$(dirname "$0")"; sh build.sh >/dev/null
CLI_DIR="$PWD"
V="$PWD/_out/vaken"; F="$PWD/fake_app.py"
[ "$("$V" --version)" = "vaken $(cat VERSION)" ] || { echo "vaken test: --version differs from VERSION"; exit 1; }
"$V" --help | grep -q "Examples" || { echo "vaken test: --help has examples"; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; mkdir -p "$T/w"
python3 -I - "$T" <<'PY'
import struct, sys
t = sys.argv[1]
cube = [(-1,-1,-1),(1,-1,-1),(1,1,-1),(-1,1,-1),(-1,-1,1),(1,-1,1),(1,1,1),(-1,1,1)]
faces = [(1,2,3,4),(5,6,7,8),(1,2,6,5),(2,3,7,6),(3,4,8,7),(4,1,5,8)]
open(t + '/cube.obj', 'w').write('# a cube\n' + ''.join('v %g %g %g\n' % v for v in cube) + 'vn 0 0 1\n' + ''.join('f %s\n' % ' '.join('%d//1' % i for i in f) for f in faces))
open(t + '/neg.obj', 'w').write('v 0 0 0\nv 1 0 0\nv 0 1 0\nv 0 0 1\nf -4 -3 -2\nf 1/1/1 2/2/1 4/3/1\n')
open(t + '/a.stl', 'w').write('solid x\nfacet normal 0 0 1\nouter loop\nvertex 0 0 0\nvertex 2 0 0\nvertex 0 3 0\nendloop\nendfacet\nfacet normal 0 0 1\nouter loop\nvertex 2 0 0\nvertex 2 3 0\nvertex 0 3 0\nendloop\nendfacet\nendsolid x\n')
tri = [((0,0,0),(1,0,0),(0,1,0)), ((0,0,0),(0,1,0),(0,0,1)), ((0,0,0),(0,0,1),(1,0,0)), ((1,0,0),(0,0,1),(0,1,0))]
with open(t + '/b.stl', 'wb') as f:
    f.write(b'binary stl header'.ljust(80, b' ')); f.write(struct.pack('<I', len(tri)))
    for a, b, c in tri: f.write(struct.pack('<12fH', 0, 0, 0, *a, *b, *c, 0))
open(t + '/a.ply', 'w').write('ply\nformat ascii 1.0\nelement vertex 4\nproperty float x\nproperty float y\nproperty float z\nelement face 2\nproperty list uchar int vertex_indices\nend_header\n0 0 0\n1 0 0\n1 1 0\n0 1 0\n3 0 1 2\n4 0 1 2 3\n')
with open(t + '/b.ply', 'wb') as f:
    f.write(b'ply\nformat binary_little_endian 1.0\nelement vertex 4\nproperty float x\nproperty float y\nproperty float z\nproperty uchar red\nproperty uchar green\nproperty uchar blue\nelement face 4\nproperty list uchar int vertex_indices\nend_header\n')
    for p in [(0,0,0),(1,0,0),(0,1,0),(0,0,1)]: f.write(struct.pack('<3f3B', *p, 200, 100, 50))
    for q in [(0,1,2),(0,2,3),(0,3,1),(1,3,2)]: f.write(struct.pack('<B3i', 3, *q))
import json, base64
pos = struct.pack('<12f', 0,0,0, 1,0,0, 1,1,0, 0,1,0)
idx = struct.pack('<6H', 0,1,2, 0,2,3)
binb = pos + idx
doc = {"asset":{"version":"2.0"},"scene":0,"scenes":[{"nodes":[0,1]}],
 "nodes":[{"mesh":0,"translation":[10,0,0]},{"mesh":0,"translation":[0,0,5],"scale":[2,2,2]}],
 "meshes":[{"primitives":[{"attributes":{"POSITION":0},"indices":1,"material":0}]}],
 "materials":[{"pbrMetallicRoughness":{"baseColorFactor":[1,0,0,1]}}],
 "accessors":[{"bufferView":0,"componentType":5126,"count":4,"type":"VEC3"},{"bufferView":1,"componentType":5123,"count":6,"type":"SCALAR"}],
 "bufferViews":[{"buffer":0,"byteOffset":0,"byteLength":48},{"buffer":0,"byteOffset":48,"byteLength":12}],
 "buffers":[{"byteLength":60}]}
j = json.dumps(doc).encode(); j += b' ' * (-len(j) % 4)
bp = binb + b'\0' * (-len(binb) % 4)
open(t + '/m.glb', 'wb').write(b'glTF' + struct.pack('<II', 2, 12 + 8 + len(j) + 8 + len(bp)) + struct.pack('<I4s', len(j), b'JSON') + j + struct.pack('<I4s', len(bp), b'BIN\0') + bp)
doc["buffers"] = [{"byteLength":60, "uri":"data:application/octet-stream;base64," + base64.b64encode(binb).decode()}]
open(t + '/m.gltf', 'w').write(json.dumps(doc))
# a triangle STRIP (mode 5) and a FAN (mode 6): four vertices, two triangles (they were "no triangles" before 0.2.5)
for mode, nm in ((5, 'strip'), (6, 'fan')):
    sb = struct.pack('<12f', 0,0,0, 1,0,0, 0,1,0, 1,1,0)
    sd = {"asset":{"version":"2.0"},"scene":0,"scenes":[{"nodes":[0]}],"nodes":[{"mesh":0}],
          "meshes":[{"primitives":[{"attributes":{"POSITION":0},"mode":mode}]}],
          "buffers":[{"byteLength":48}],"bufferViews":[{"buffer":0,"byteOffset":0,"byteLength":48}],
          "accessors":[{"bufferView":0,"componentType":5126,"count":4,"type":"VEC3"}]}
    sj = json.dumps(sd).encode(); sj += b' ' * (-len(sj) % 4)
    open(t + '/' + nm + '.glb', 'wb').write(b'glTF' + struct.pack('<II', 2, 12 + 8 + len(sj) + 8 + len(sb)) + struct.pack('<I4s', len(sj), b'JSON') + sj + struct.pack('<I4s', len(sb), b'BIN\0') + sb)
open(t + '/bad.glb', 'wb').write(b'glTF' + struct.pack('<II', 2, 12))
open(t + '/bad.obj', 'w').write('this is not a model\n')
open(t + '/empty.obj', 'w').write('# nothing\n')
PY
fail() { echo "vaken test: $1"; echo "$out"; exit 1; }
chk() { out=$("$V" --info "$1" 2>&1) || fail "info $1"; echo "$out" | grep -q "vertices: $2" && echo "$out" | grep -q "triangles: $3" || fail "$1 wants $2 vertices and $3 triangles"; }
chk "$T/cube.obj" 8 12; chk "$T/neg.obj" 4 2; chk "$T/a.stl" 4 2; chk "$T/b.stl" 4 4; chk "$T/a.ply" 4 3; chk "$T/b.ply" 4 4
out=$("$V" --info "$T/a.stl"); echo "$out" | grep -q "size: 2.0 x 3.0 x 0.0" || fail "the size of the text STL: $out"
chk "$T/m.glb" 8 4; chk "$T/m.gltf" 8 4; chk "$T/strip.glb" 4 2; chk "$T/fan.glb" 4 2
out=$("$V" --info "$T/m.glb"); echo "$out" | grep -q "size: 11.0 x 2.0 x 5.0" || fail "the nodes of a GLB must move and scale the mesh: $out"
echo "$out" | grep -q "colour: #ff0000" || fail "the colour of the material: $out"
rc=0; out=$("$V" --info "$T/bad.glb" 2>&1) || rc=$?; [ $rc = 1 ] || fail "a GLB without chunks must fail ($rc)"
rc=0; out=$("$V" --info "$T/bad.obj" 2>&1) || rc=$?; [ $rc = 1 ] || fail "a file that is no model must fail ($rc)"
rc=0; out=$("$V" --info "$T/empty.obj" 2>&1) || rc=$?; [ $rc = 1 ] || fail "a model without triangles must fail ($rc)"
rc=0; out=$("$V" --info "$T/none.obj" 2>&1) || rc=$?; [ $rc = 1 ] || fail "a missing file must fail ($rc)"
rc=0; out=$("$V" 2>&1) || rc=$?; [ $rc = 2 ] || fail "no file ($rc)"
rc=0; out=$(env -u CMF "$V" "$T/cube.obj" 2>&1) || rc=$?; [ $rc = 1 ] && echo "$out" | grep -q cmf || fail "outside cmf"
# the window
out=$(python3 -I "$F" "$V" "$T/w" one "$T/cube.obj") || fail "show"
echo "$out" | grep -q "^open 480 270" || fail "the size of the picture"
n=$(echo "$out" | grep '^present' | head -1 | sed 's/.*nonbg=\([0-9]*\).*/\1/'); [ "$n" -gt 2000 ] || fail "a cube is drawn (nonbg=$n)"
echo "$out" | grep -q "size-ok" && echo "$out" | grep -q "^close" || fail "the file has the size of the picture, q closes"
out=$(python3 -I "$F" "$V" "$T/w" turn "$T/cube.obj") || fail "turn"
hs=$(echo "$out" | grep '^present' | sed 's/present \([0-9a-f]*\) .*/\1/' | tr '\n' ' ')
set -- $hs; [ "$1" != "$2" ] || fail "a drag must turn the model ($hs)"
solid=$(echo "$out" | grep '^present' | tail -3 | head -1 | sed 's/.*nonbg=\([0-9]*\).*/\1/'); wire=$(echo "$out" | grep '^present' | tail -2 | head -1 | sed 's/.*nonbg=\([0-9]*\).*/\1/')
[ "$wire" -lt "$solid" ] || fail "wire (nonbg=$wire) shows less than solid (nonbg=$solid)"
out=$(python3 -I "$F" "$V" "$T/w" pinch "$T/cube.obj") || fail "pinch"
a=$(echo "$out" | grep '^present' | sed -n 1p | sed 's/.*nonbg=\([0-9]*\).*/\1/'); b=$(echo "$out" | grep '^present' | sed -n 2p | sed 's/.*nonbg=\([0-9]*\).*/\1/')
[ "$b" -gt "$a" ] || fail "two fingers apart make it larger ($a, $b)"
out=$(python3 -I "$F" "$V" "$T/w" keys "$T/b.ply") || fail "keys"
[ "$(echo "$out" | grep -c '^present')" -ge 5 ] || fail "each key draws again: $out"
out=$(python3 -I "$F" "$V" "$T/w" cross "$T/a.stl") || fail "the cross"
echo "$out" | grep -q "^close" && fail "the window was closed by the app: no close of ours" || true
echo "vaken tests: ok"
sh "$CLI_DIR/test_cli.sh" || exit 1
