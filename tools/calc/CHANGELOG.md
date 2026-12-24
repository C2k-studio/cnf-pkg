# calc changelog

## Unreleased
* **Added: `calc completion bash|zsh`**: the script that completes the commands and flags of `calc` from `calc --words` (the CLI standard, section 1; made by `tools/_gh/apply_completion.py`).
* **Changed: the 17 loops of the source are written in the counting form of the language** (`for i = a < b; i++`; `tools/loop_migrate.py`): the tests of the tool pass as before.

## 0.3.3
* **Fixed: an unknown long option was read as an expression and exited 1** (`calc --no-such-option-xyz`): a word that starts with two dashes now stops with `calc: unknown option "..."`, `see: calc --help` and exit code 2 (CLI-STANDARD section 3); a negative number has one dash and is not affected. Test in `test.sh`.

## 0.3.2
* The standard of the command line (docs: CLI-STANDARD): `--words` and a USAGE page.

## 0.3.1
* **Changed:** the keyboard key by key (raw mode) is `Term::raw_on` / `raw_keys` / `raw_full` / `raw_off` of the library, not a copy of the termios code.
* **Changed:** system calls are made by name (`Sys::tty_get`, `Sys::read_at` ...) instead of by number.

## 0.3.0
* **Added:** logic (`&& || !`, `nand nor xnor`, `imp`), bit tools (`bit setbit clrbit togbit mask signed rotl rotr clz ctz parity`), science (`n!`, `ncr npr logb root asinh acosh atanh sign int frac`), constants (`c0 g0 G h hbar qe me mp NA kB Rgas phi`), `deg` / `rad`.
* **Added:** every result also in science form (`sci`); the screen shows dec, hex, bin, oct, sci and the character.
* **Changed:** the screen is typed on the keyboard, with a cursor in the line; the keys to tap are gone. `&&` and `||` now give true or false (the bit forms are `&` and `|`).
* **Fixed:** your variable `h` (and others) comes before a constant of the same name.

## 0.2.0
* **Added:** `calc` alone is a calculator on the whole screen: the history, the line with its result as you type, hex and binary, keys to tap or type. The old prompt is `calc -l` (pipes work as before).
* **Fixed:** none.

## 0.1.1
* **Fixed:** an empty line (a press of Enter) left the prompt; now it only shows the prompt again. `exit`, `quit`, `q` or Ctrl-D leave. The binary form is written in whole groups of four (`0b0001_0110`, not `0b1_0110`).

## 0.1.0
* **Added:** the tool `calc`, a calculator for the terminal: `calc "1 + 2 * 3"`, or `calc` for a prompt (an empty line leaves). Whole numbers are 64 bit and are shown in decimal, hex, binary and octal; numbers with a point are doubles (12 digits). Number forms `255 0xff 0b1111_1111 0o377 16#ff 3.14 1e3`; operators `+ - * / // % mod **`, `<< >>`, `< <= > >= == !=`, bit operations `and &`, `or |`, `xor`, `not ~`; functions `sqrt cbrt sin cos tan asin acos atan atan2 sinh cosh tanh exp ln log log2 abs floor ceil round trunc min max pow hypot gcd lcm fact popcount bswap deg rad`; names `pi e tau ans` and your own (`x = 5`). `-q` prints only the value.
