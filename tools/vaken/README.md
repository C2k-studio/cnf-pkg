# vaken: look at 3D models

```
vaken ship.obj          the model in a window of exshell (the screen window, 0.1.112 or newer)
vaken part.stl          STL, text or binary
vaken scan.ply          PLY, text or binary (little endian)
vaken car.glb           GLB / glTF (the parts of the scene and the colour of the materials)
vaken --info FILE       what is in the file: vertices, triangles, size (no window)
```
A finger on the window **turns** the model, two fingers **make it larger or smaller**. Keys: arrows turn, `+` `-` size, `w` solid / wire /
both, `s` spin, `r` back to the start, `q` or Esc ends.

* **Reads:** OBJ (faces with `a`, `a/t`, `a/t/n`, `a//n`, negative numbers, any number of corners), STL (the corners that are the same are
  one vertex), PLY (text and binary little endian; the faces may have any number of corners). GLB / glTF: the parts keep their places and a material gives its colour; textures,
  animations and Draco / meshopt packing are not read yet. The other formats have one colour. The light comes from the side of the eye.
* **How:** this program draws the model itself (a z-buffer, 480 x 270 dots; 20 thousand triangles are no trouble) and gives the picture
  to the window; nothing of the app is asked for but the window. Textures and the drawing by the graphics chip
  (Vulkan, through the library `vulkan`) are the next steps.

## Install
```
cnf install vaken
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s vaken     # with curl 
```
Both check the SHA-256 of the file before anything is installed. Update later with the same command.

## A short lesson
1. Put a model in your folder (`cube.obj`, or an STL from a 3D printer site).
2. `vaken --info cube.obj` says how many vertices and triangles it has and its size.
3. `vaken cube.obj` opens the window; turn it with a finger, zoom with two.
4. Press `w` for the wire, `s` to let it spin, `q` to end.

## Build
```
sh build.sh            # JCMP=path chooses the compiler
sh test.sh             # needs python3
```

**Licence:** Mozilla Public License 2.0 (`LICENSE` in this folder).
