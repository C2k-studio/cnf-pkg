# How to write programs (a tour)

For: a person who has the tools and wants to write a first program. Assumes `jexcmp` is installed (`cnf install jexcmp`).

```
fcode hello.jex                  # Esc leaves, Ctrl-S saves.  void main() { cout << "hi\n"; }
jexcmp hello.jex -o hello && ./hello
makej init -pro mytool            # a project with the right structure (src/, tests/, docs/, manifest.toml ...)
cd mytool && makej test && makej run
makej init -game                  # a game with Jaric Engine (library <gamej>) and 5 lessons: makej play1 ... play5
makej apk                         # the game as an Android app;  makej pack = a .jc;  makej dist = every system in manifest.toml
makej init -ai                    # a small neural network (library <xtorch>)
```
* The language: [github.com/C2k-studio/Jcmp](https://github.com/C2k-studio/Jexcmp) (`docs/LANGUAGE.md`; every example compiles). Libraries are used with `#import <name>`; your own files with `#import "name"`.
* `jexcmp -d prog.jex` finds memory errors; `jexcmp -l lib.jex -o lib.so` makes a shared library (`export` marks the entry points); `jexcmp -target arm32` builds for 32-bit ARM.
* A game: `Game g = Game::open("title"); while g.running() { g.begin(); ...draw...; g.end(); } g.close();` (clear, rect, circle, text, art, held, hit, touch, sound). In the app it draws on a surface with the graphics chip; in a terminal with half blocks.
