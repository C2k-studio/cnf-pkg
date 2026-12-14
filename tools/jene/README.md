# jene: make, build and run a game

`jene` makes and runs games with jex (it makes games (the engine and its libraries are in the repository Jaric-Engine).

```
jene -c NAME    new project in the folder NAME (a game that runs)
jene -b         build the project of this folder (bin/)
jene -rc        run it in the console
jene -rec       reset the cache
```
The project file `NAME.jene` is short TOML. `jene` calls the compiler `jexcmp`, the compiler comes with `cnf install jexcmp`.
License: MPL-2.0. Build: `JCMP=path sh build.sh`. Test: `sh test.sh`.

## Commands
| command | what it does |
|---|---|
| `jene -c NAME` | a new project folder with `NAME.jene` and `src/main.jex` |
| `jene setup NAME [-term|-2d|-pro]` | a whole project with every folder and a starter |
| `jene -b` | build the project in this folder into `bin/` (with `jexcmp`) |
| `jene -rc` | build and run |
| `jene --help`, `jene --version` | help, version |

The 2D starter needs the libraries: `jex install gamelib deflate png sprite tilemap phys2d`.

## A short lesson
```
jene -c snake      # the folder snake/ with snake.jene and a small game
cd snake
jene -b            # builds bin/snake with the compiler
jene -rc           # runs it in the console: the arrows move, Esc ends
```
The game source is in `src/`; the first game is a square that the arrows move.

## Install
```
cnf install jene
curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install.sh | sh -s jene
```

## A whole project
```
jene setup mygame -2d      tiles, a body, a camera, a sprite (needs: jex install png sprite tilemap phys2d, one by one)
jene setup mygame          the terminal game
jene setup mygame -pro     the same as -2d with a README
```
The folders: `src/` the program, `assets/` pictures sounds fonts, `scenes/`, `shaders/`, `lib/`, `bin/`.
