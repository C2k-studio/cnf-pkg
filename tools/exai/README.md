# exai: small AI models on the NPU of the phone

`exai faces photo.jpg` finds the faces in a picture. The network runs on the NPU (through Android NNAPI) and is written in Jex.

```
exai faces photo.jpg                  the boxes of the faces: x, y, width x height, how sure
exai faces photo.jpg -o out.png       also draws the boxes and the eyes into a new picture
exai faces photo.jpg -s 640           a finer look, for small faces (slower)
exai faces photo.jpg --min 0.9        only the very sure ones (0.1 to 0.99; without it 0.7)
exai scan                             look through the front camera: boxes on the faces; q or the cross ends it
exai scan --once --keep me.jpg        end at the first face and keep that picture
exai scan --back --timeout 30         the back camera, at most 30 seconds
exai look photo.jpg                   the colours and the light of a picture (plain code: red 62%, white 30%; dark, bright, backlit)
exai info                             is there an NPU, where is the model
```

`scan` needs the camera of the exshell app (0.1.99 or newer); the phone asks for the permission the first time. It looks about once or
twice a second. Pictures: JPEG (not progressive) and PNG (not interlaced). It **finds** faces; it does not say whose they are.
It needs a phone whose Android shows an NPU to apps (tried on a Kirin 990, Android 10: about 10 ms for a look at 320 x 320).

## The model
YuNet (OpenCV Zoo), 53 thousand numbers, MIT licence: `model/LICENSE-YuNet`, from
<https://huggingface.co/opencv/face_detection_yunet>. `model/convert.py` turned the ONNX file into the small format of exai. The first
run fetches `yunet.exm` (220 KB) into `~/.exai/` and checks its SHA-256; `EXAI_MODEL=FILE` names another place. The test picture is a
NASA portrait (public domain).

## Install
```
cnf install exai
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s exai     # with curl
```

## A short lesson
1. `exai info` must say `NPU: yes`.
2. Take a photo, then `exai faces /sdcard/DCIM/Camera/NAME.jpg`.
3. See it: `exai faces NAME.jpg -o boxes.png` and open `boxes.png`.
4. Small faces in a large picture: add `-s 640`.

## Build
```
sh build.sh            # needs the library npu 0.3.0 or newer (JCMP=path, J2K_PATH=libraries)
sh test.sh
```

**Licence:** Mozilla Public License 2.0 (`LICENSE`); the model has its own (MIT).
