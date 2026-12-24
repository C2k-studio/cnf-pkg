# Changelog

The versions of jexcmp are the versions of the compiler: the details are in the CHANGELOG of the Jexcmp repository.

## 1.2.49.16
* **Fixed: `-target arm32` hung when the program has more than 2048 functions** (`jcmp/jc_a32.j`, `a32_finish`: `char reach[2048]` against `A32_MAXF` = 8192 functions; the writes past the array made the compile of the compiler itself for ARM32 run for ever once the RISC-V back end made it 2,154 functions; found with a debug print of the function names (`-dbgf` in a scratch build): the last function seen was `main`, the hang was in `a32_finish`): the array is 8192. Before: `bin/jcmp -target arm32 jcmp/jcmp.jex` ran more than 45 minutes of CPU without ending (it is what `package_release.sh` and `tools/selfhost32.sh` do); the release-15 sources (fewer functions) built in under 2 minutes.
* **Measured: the RISC-V back end after the register work** (the compiler of f1ae4a8; it builds to the same bytes as the one the sample ran with): `tools/rv_check.sh` 409 of 409 programs agree with ARM64 on qemu-riscv64 (406 before; the 3 thread tests t178, t714, t823 passed within the script's two tries: the qemu race is not fixed, only not hit this run). simu-rv64 instructions executed, baseline -> now: fib 2,204,033 -> 1,095,759 (-50 %); i32_loop 5,483,738 -> 1,692,711 (-69 %); sha256 20,763,727 -> 6,364,088 (-69 %); matmul 5,615,795 -> 1,909,727 (-66 %); vec3 24,083,555 -> 9,695,878 (-60 %); memory accesses fib 1,497,048 -> 440,749, matmul 3,975,462 -> 350,352. Code of fib 162,720 -> 89,012 bytes. qemu-riscv64 wall time of the full-size benches (emulation on a loaded phone, one run, not the 

## 1.2.49.15
* **Changed: every `for i in a..b` of the project is written in the counting loop of the owner, `for i = a < b; i++`** (spec 111; `tools/loop_migrate.py`): 1,209 loops in 269 files of this repository: `std/` 283 (and `Library/`, made by `gen_std.sh`), the sources of the compiler `jcmp/` 40, `test/` 869 (except `t54_for_range`, `t255_range_vars`, `t354_fail_raw_range`, `t367_ranges_rotate`, `t368_counted_loops`, `t428_warn_oldlen`, `t371_ast_probe`: they test the range form or a warning inside a loop head), `examples/` 41, `tools/` 18. The counter is an `int` now (32 bits); the whole suite and the bootstrap (`.jasm` 7,085,141 -> 7,086,481 bytes) are the check. Lesson 4 of the tutorial says so.
* **Fixed: the counting loop refused a text or a character in its bound** (`for i = 0 < "ab".len; i++` gave "this for loop mixes two forms"; `for_count` in `jc_expr.j` copies a text or a character whole now). Test `t883_loop_header_temp` has one.
* **Known limit:** a warning inside the head of a counting loop shows the rewritten text and a shifted column (`t428_warn_oldlen`); see `docs/plan-parts.md`.
* **Changed: the compiler's own sources no longer use a word of the language as a name** (82 places in 14 files of `jcmp/`: `reg` -> `rg`, `fn` -> `fun`, `raw` -> `rw`, `frame` -> `frm`, `shl` -> `shlv`, `loop` -> `lp`, `align` -> `alg`, `in` -> `inp`, `itf` -> `iface`, `local` -> `loc`, `fnd` -> `fdd`, `f32` -> `is32` inside one function each); `jexcmp -Wreserved-name jcmp/jcmp.jex` now sa

## 1.2.49.14
* **Added: x86-64 keeps the variables of a function in registers** (`op_promote` in `jcmp/jc_opt.j`, called before the passes when the target is x86-64): a plain 8-byte local whose address is never taken lives in one of the registers x19 .. x25 that the function does not use, instead of a cell of the frame; a loop of 2,000,000 turns went from 68,146,628 to 46,101,309 instructions (simucli count, -32%), same result; debug flags `-nopromote`, `-pmmax N`, `-pmmin N`, `-pmfn N`.
* **Fixed: the live intervals of the x86-64 allocator were made in the order of the arrays, not of the code** (`x64g_intervals`, `x64g_assign`, new `x64g_pos` / `x64g_ord`): after `op_merge_blocks` the chain of a block is at the end of the arrays, so the interval of a loop whose header came later in the arrays was wrong and a register could hold two values at once; found by promotion (a 12-line program gave another result); debug flags `-x64map`, `-x64max N`, `-iroff N`.
* **Added: `docs/learn/using-the-compiler.md`** (Teach / Read / Show, every output run on 2026-12-23): compile and run, read an error (`file:line:col`, the marks, `help:`), `-d` (bounds check and leak report), `-target x64` with qemu, `-emit-asm` / `-asm`, `simucli stats`; linked from `docs/learn/README.md`.

* **Changed: test `t684_general_libs`** follows `bigint 0.2.0` (`add`, `sub`, `mul` and `compare` take a `BigInt^`: `f.mul(@fi)`): the test failed to compile after the libraries of the library window were merged.

* **Added: `docs/SY

## 1.2.49.12
**A speed and language version: the x86-64 back end keeps more values in registers (the loops of the benchmarks are 1.3 to 3.6 times faster on a real x86-64 machine), and the words `spawn`, `await` and `async` are in the language.**
* **Changed: x86-64 registers by live intervals** (`x64g_intervals`, `x64g_assign` in `jc_x64g.j`; new tables `x64g_ilo`, `x64g_ihi`, `x64g_idef`, `x64g_nxtst`, `x64g_headst`, `x64g_regend`, `x64g_regv`): a linear scan over the intervals of the vregs (an interval is made longer over a loop when the value is carried to the next turn) replaces the five registers that were given to the five most used vregs for the whole function; vregs whose intervals do not overlap share a register, and the one with the fewest uses goes to its cell when the registers are full.
* **Changed: rsi, rdi, r8 .. r11 for vregs that live over no call** (`x64g_clobbers`, `x64g_cum`): six more registers, nothing to save; an instruction that is not in the list of plain instructions (a call, a system call, an atomic, ...) counts as a place where they change.
* **Changed: a result that lives in a register is made in that register** (`IR_CONST`, `IR_COPY`, `IR_ADD`, `IR_SUB`, `IR_AND`, `IR_OR`, `IR_XOR` in `x64g_instr`): no trip through rax and no copy back (`add $1,%rbx`).
* **Measured** (`xr/bench.sh`, `.github/workflows/bench.yml`, GitHub Actions, AMD EPYC, against gcc -O2; `docs/bench-x86-2026-12-22.md`): `i32_loop` 761 -> 211 ms (17.3x -> 5.3x of gcc), `sha256` 280 -> 171 ms 

## 1.2.49.11
**A fix version: wrong code from the optimizer is fixed, the tables of the compiler grow with the program, and the C99 minimum limits are met.** The list below is everything of this version.
* **Added: `itf` grows (spec 138).** A method with a body inside an `itf` is a default: a struct that says `impl Name` may leave it out (`t865_itf_default_method`; new table `svbody`, flag `abs_semi`). `impl Name for Type { methods }` gives an interface to a struct that already exists (new `parse_impl_for`, table `imp_ty/imp_it`; error "this impl does not write a method of its interface", `t868`). A generic may ask for it: `T largest<T impl Shape>(T a, T b)` (new table `tpl_bound`; error "the type 'X' does not implement the interface 'Shape'", `t867`; `t866`). Tested on ARM64, ARM32 and x86-64. Not yet: a default method through `impl ... for` (an error says so), `Name^` of a struct that got its interface by `impl ... for`, `alias` (waits for the owner).
* **Changed: expected pictures of `t242_gfx_solar`, `t245_blackhole_color`, `t246_logo`** (3 `.out` files): the library `screen` 0.9.189 made `Screen::glow` symmetric (the second blur round read the buffer it was writing), so the glow of these pictures changed; x64 check 409 same as ARM64.
* **Fixed: `j2k_asm.jex` and `gen_std.sh` after the table change:** the stand-alone assembler cuts its tables itself (`tbl_get`, `tables_init_jc_asm`); `gen_std.sh` no longer writes the old `@lvl_name` text back into `jc_std.j` (a regeneration had made `

## 1.2.49.10
**A small version: three more checks of the ownership system, a time out on the sockets of a network client, and the answer of an HTTP request as one type (`HttpResponse`, `Net::request`).**
* **Added: ownership m4, the warning `-Wown` "this returns the address of a local variable"** (`jcmp/jc_stmt.j` `return`, `jcmp/jc_expr.j` the `@` handler sets `at_local_plain`): `return @x;` where `x` is a plain local (not a pointer, not a dynamic array, no `[ ]` `.` `^` after it); not inside `unsafe { }`. **Limit (written in docs/plan-parts.md):** only this plain form is found. Test `t852_own_return_local` (+ `.warn`, `.out`).
* **Added: ownership m5, the warning `-Wown` "this pointer is only lent to the function; storing it here keeps it ..."** (`jc_stmt.j` `parse_assign_core`): `target = p;` where `target` is a field, an element or a global and `p` is a parameter without `own`. **Limit:** only this plain form. Test `t853_own_lent_store` (+ `.warn`, `.out`).
* **Added: ownership m6, the warning `-Wown` "points into the array ... that has grown since (push may move it)"** (`jc_expr.j`: `lloan[]`, `lloanbad[]`, `at_arr_li`, `loan_break`, `loan_read`; `jc_stmt.j` declarations and `parse_assign`): `int^ first = @a[i];` then `a.push(...)` then a read of `first`, on the straight line of one function. **Limit:** one function, the straight line. Test `t854_own_array_loan`. The six audit programs of `test/ms_audit` (m1 .. m6) each give their warning now.
* **Changed: the ownership check found a

## 1.2.49.9
**A small version: the second check of the ownership system (a lent pointer cannot be freed), and the x86-64 test kit is published.**
* **Added: `-Wown` warning "this pointer is only lent to the function, it cannot be freed here"** (ownership step m3, docs/syntax-design.md 135): a pointer parameter without `own` that is given to `Mem::free` inside the function. `own int^ p` is not warned; a block `unsafe { }` is not checked. Files: `jcmp/jc_stmt.j` (parse_function records the offsets of the lent pointer parameters in `bpar_off[16]`, `bpar_n` is reset for each function), `jcmp/jc_expr.j` (the check at the call of `Mem__free`; `unsafe_depth` moved here from jc_stmt.j so that it is declared before use).
* **Changed: the expected messages of `t171_warn_owner`** (`test/t171_warn_owner.warn`): its function `take(void^ p) { free(p); }` frees a pointer that is only lent, so it now gets the new warning (2 warnings -> 3).
* **Added: the x86-64 test kit of this version is a file of the release** (`x86kit-1.2.49.8.tar.gz` / `.zip` + `SHA256SUMS`, built by `tools/mkx86kit.sh`: 409 Linux programs, 404 Windows programs; every Windows program gives the expected output on simucli) (the project runs it on real x86-64 machines first; the issue #2 is the place for the results). The kit of 1.2.49.9 is built the same way.
* **Measured:** the whole suite with the J2K compiler: 1059 passed, 0 failed (before this change 1057 + the new test t851 and the changed t171).
* **Added test:** `t851_own_lent_

## 1.2.49.8
**A small version: the first step of the ownership system (`own`, `own(p)`, `unsafe { }`, `-Wown`), the release in four complete packages, and the tests of the name searches.**
Ownership system, step 10.5a (docs/syntax-design.md 135, 135.1, 135.2; the owner chose way B, `own`, `unsafe`, `own(p)` at the call). **Not an error or a warning of old code: only new words.**
* **Added: the parameter modifier `own`** (`void eat(own int^ x)`): the function takes the ownership of the pointer and frees it at every way out of its body (the same records as a local made by `alloc`). Before, `eat(move(p))` with a plain parameter leaked the block (measured: `-d` reported 1 block, 16 bytes never freed); with `own` there is no leak. `own` is read as a modifier only before a pointer parameter and only when no struct is named `own`; a name `own` (`int own = 5;`) works as before. jc_stmt.j `parse_function`.
* **Added: `own(p)` at the call** is read as `move(p)` (one token rewrite in jc_lex.j, so the text path and the tree path do not change); it is read so only when no function is named `own`.
* **Added: an `own` parameter must be given with `own(p)` or `move(p)`**; a plain `eat(p)` is an error: "this parameter takes the ownership (it is an own parameter)" with the help "give it away at the call: write own(p) (or move(p)); a plain name only lends". New table `fpown[16 * function]` in jc_expr.j, checked in `parse_args`.
* **Added: the block `unsafe { ... }`** (a block for the unchecked pointer oper

## 1.2.49.7
**A small version: the compiler builds a program about 17 % faster, and `bootstrap.sh` can be repeated.**
Measured on the phone (hello with `#import <stdlib>`, best of 7, no cache): 282 ms -> 235 ms (-17 %); the self-compile of the compiler is unchanged in output (jcmp2 == jcmp3 byte for byte); the suite: 1034 passed + docs_gate.
* **Changed: `find_define` (jcmp/jc_lex.j).** New table `def_fc[256]` (1 = some `#define` name starts with this character). `find_define` returns -1 at once when the first character of the name is not in the table, and compares the first character of an entry before it calls `str_eq`. The table is filled in `add_define` and where a program `#define` ends its name, and cleared in `lex_init`. Before: every identifier of the source was compared with every define by `str_eq` (15 % of the build time in the profile).
* **Changed: first-character test before `str_eq` in 7 more searches:** `find_struct`, `find_field`, `find_enum`, `find_local` (jcmp/jc_expr.j), the template search `gen_find_tpl` (jc_gen.j), the name search of the IR (jc_ir.j), the local search of the AST (jc_ast.j) and the function table of the AST lowering (jc_astlow.j). The result is the same; the call is not made when the first characters differ.
* **Changed: `hint_add` (jcmp/jc_expr.j).** The entry is made in a small local buffer and copied to `hint_buf + hint_len`; before, `str_len` scanned the whole buffer (up to 16 KB) three times for every entry.
* **Changed: `bootstrap.sh` compiles 

## 1.2.49.6
**A small version: words for a kernel (memory access, sections, `isr`), a line table, and two x86-64 fixes.**
* **Added: `Mem::read8/16/32/64` and `Mem::write8/16/32/64`** (decision 134.1): library functions for a device register or a physical address.
* **Added: `section("name")` and `align(N)` before a variable or a function, and `-layout FILE`** (decision 134.2): the place of code and data in the output (`section .boot at 0x40000000`, `section .text after .boot align 4096`); the assembler knows `.org`.
* **Added: the word `isr`** (decision 134.3), an alias of `interrupt`.
* **Added: `-xlines FILE`** (design 53): the source line of each range of code (ARM64, statement granularity); ranges close at the end of each function.
* **Fixed (x86-64): `init()` of global structs now runs before `main`**, and the struct copy of a packed struct copies the tail byte by byte. 54 more programs are in the x86-64 check list (409).
* **Fixed: the stand-alone assembler `j2k_asm` builds again** (its line-table variables moved into `jc_asm.j`).

## 1.2.49.5
**A small version: the progress bar leaves `std/net.j`.**
* **Changed: the progress bar is no longer in `std/net.j`.** The bar, its state and the two text helpers (`http_show_progress`, `http_size_text`, `http_time_text`) are removed; the parameter `show` of `Net::http.download` / `try_download` / `http_download_to` stays and is ignored, so a program that passes it still compiles and downloads, without a bar. A program that wants a bar uses the library **libcgate** (`#import <cgate>`: `Cgate::get`, `get_many` with parallel downloads). The network work stays in `net.j`: TCP, HTTP and TLS. Suite: see the release notes of the next version.

## 1.2.49.4
**A small version: `packed struct`.**
* **Added: `packed struct Name { ... }`** (spec 133, the owner's form): no filling between the fields, the size is the sum, a field may be at any byte. The assembler writes `ldur` / `stur` for an offset that is not a multiple of the size (-256 .. 255; a negative offset is no longer written as garbage), and a copy of a struct whose size is not a multiple of 8 ends with 4, 2, 1 bytes (the helper `j2k_copy` and the tree) so that nothing next to it is touched. `packed` is a word of `jexcmp -words`. ARM64 only so far; test t832.

## 1.2.49.3
**A small version: the core layer for an OS, `-nofp`, the x86-64 / Windows set of the friend.**
* **Added: `-nofp`** (the switch of a kernel build): no FP / SIMD register at all. A float or `vec` in the code is an error that shows the line; the vector loops are off (`-novec` is implied); the start code of a machine does not switch the FP / SIMD unit on. Tests t831.
* **Added: the core layer.** `-nostd`, `#!nostd` and `#target bare` keep the words of the machine: `Cpu::`, `Atomic::`, `Bit::`, `Cache::` and `Mem::barrier*` (single instructions, no heap, no system call; unused functions cost nothing). Before, they were "unknown name" because they lived in the runtime that `-nostd` leaves out. **An OS is compiled with `-nostd`.** `Cpu::require_check` (the check of `#require cpu "crc32"`) moved out of `Cpu` into the runtime as `rt_cpu_require`. New file `std/rt_core_mem.j` and `Library/runtime_core.j`; test t830.
* **Added: the example `examples/kernel/regs/` and the lesson 22** (the registers in a kernel: the map, the boot, a switch of two tasks with `frame Context`).
* **Added (x86-64 / Windows; the friend's patches, merged):** fused multiply-add on x86-64 with a cpuid check and a fallback (0002); doubles kept in xmm8-13 (0003); a load that was just stored is not loaded again, and a jump whose true branch is the next block jumps on the opposite condition (0004: a float loop 1.084 s -> 0.621 s); `SendMessageW` and `GetWindowTextW` for window programs (0037); **Windows trusts the 

## 1.2.49.2
**A small version: smaller programs, the OS block `fnos`, and fixes; the language does not change for programs that do not use `fnos`.**
* **Added:** the block of an operating system **`fnos NAME { ... }`**: the same block as `#target` with an easier name (spec section 132, owner's decision). New keys: `cpu arm64;` (another CPU is a clear error: its start code is not built) and `start NAME;` (the function where the program starts, as `#start NAME`). The start code of a machine now turns the FP / SIMD unit on (CPACR_EL1), so a plain loop that the compiler writes with SIMD stores no longer dies with "Undefined Instruction" in a kernel. `fnos` is also in the word list of `jexcmp -words`.
* **Smaller programs (ARM64, ARM32, x86-64):** the size classes of the heap are made by a function at the start instead of 282 stored values (fib 6220 -> 4508 bytes; every program was 1.7 KB bigger).
* **Fixed (x86-64):** `Cpu::crc32`, `crc32c`, `crc32_u8`, `crc32c_u8` called from a function other than `main` gave "called but not made"; and `#require cpu "crc32"` stopped every x86-64 program (it reads the ARM64 AT_HWCAP). Both fixed (t491 runs on x86-64 and Windows).
* **Fixed:** a line of an `asm { }` block that the assembler does not know is an error that shows the line and says to use `raw<u32>[...]` or `Cpu::inst` (it said "bug in jexcmp").
* **Fixed:** `Native::poke32` and `poke64` are one store of their width when the address is aligned (a device register needs one access, not four bytes; 

## 1.2.49.1
**This version only fixes bugs and speeds up one ARM32 case; no new language feature.**
* **Fixed:** a `String` made in the body of a C-style `for` loop was freed at the end of the function (a crash when the loop did not run; t824). The block that the tree builds round a C `for` is not counted for the ownership events any more.
* **Fixed (x86-64):** a lifted method with more than 8 arguments read its stack arguments from the wrong place (`fnpar` counted `self` twice; t557, t825).
* **Added (Windows target):** the win64 programs: more system calls, the `-d` names, the fixed font and the USER32 / GDI32 imports for a window program; `tools/win_test.ps1` runs the suite on Windows and skips the tests that cannot run there (`tools/win_skip.txt`).
* **Faster (ARM32):** a multiplication whose high word nobody reads is one `mul` (an index or an address: `t[y*w+x]` 187 -> 167 ms); a direct copy of a frame slot into a register that holds a vreg.

## 1.2.49.0
**This version adds `#multitask` and the Windows target.**
* **Added: `#multitask`** is the directive of a loop whose iterations run in parallel; it replaces `#multithread` (owner's decision). The old name still works. Test t823.
* **Added (friend's side): the Windows (win64) target.** `-target win64` writes a PE program: files, folders, time, threads, more than one DLL, sockets; the compiler itself runs on Windows. The system layer is split into `sys_linux` and `sys_win` (the `Sys::` names stay).
* **Added (friend's side):** unsigned `u64` in the tree (compare, divide, shift, print); x86-64 frees arrays and Strings from text; the array that a call gives to another call is freed.
* **Fixed:** the array-handle hoist (a loop test block used a stale graph) segfaulted on some nested loops (t340): one loop is handled in each round now.
* **Fixed:** the register pass dropped the exit code in `exit(n)` when the number was set before other code (exit code 255, t698).

## 1.2.48.0
**This version adds Linux x86-64 (the install and the release file); ARM64 has only the small fixes listed below.**
* **Added: Linux x86-64 can install the compiler.** A compiler built for x86-64 makes x86-64 programs by default (`-target arm64` / `arm32` / `x64` stay explicit; `--version` and `-help` name the machine); `install.sh` accepts `x86_64` / `amd64` and takes the file `jcmp-linux-x86_64` of the release; `release.sh` builds that file (the ARM64 compiler writes it with `-target x64`) and lists it in `SHA256SUMS` (the friend's side: Issue #52). Test t812.
* **Fixed (found by the friend's side):** an array that a function gives, passed as an argument to another function that only looks at it (`n(mk())`), was never freed; it now has a hidden owner slot and is freed at the end of the statement, in the tree and in the text path (t811).
* **Faster (ARM64):** a `bool` local in a loop (a flag set and read in a loop with `break`) was written with 8 bytes and read with 1 byte by the tree, so the register pass kept it in memory and lost the registers of the other variables of the function (a loop counting primes 0.14 s -> 0.09 s). A `bool` local is now read like a number. A slot that is read or written in another width is no longer taken for a double (`fs_*` pass). Test t732.
* **Added (tree):** `@self.Some_value` (the address of a String or array field through a pointer), `return "text"` from a function that gives a `char^`.
* **Added (tree):** a text written in a cast, `(i64)"

## 1.2.47.0
* **Added (friend's side):** x86-64 keeps the most used virtual registers in rbx, rbp, r12-r14 (compiler for x86 6.0 -> 4.7 MB; a loop test 2.1 s -> 1.0 s).
* **Fixed (found by the friend's side, written by the same):** in a `-d` build on ARM64 a loop such as `while tab[di] != 0 { di += 1; }` over an array went wrong (it segfaulted): a peephole rule folded `add x0, xK, #c / mov xK, x0 / cmp x0 / b.cc` although the bounds check of `-d` splits the statement and the branch target still reads x0. The rule is not used with `-d`. Test t810.
* **Changed (the message):** a for loop written as `for i = 1; i < 101; i++ { }` (the counting loop and the C style mixed) said "expected 'in', but found '='" and then "unknown name 'i'". It says now what the forms are: `for i = 1 < 101; i++ { }`, `for int i = 1; i < 101; i++ { }` or `for i in 1..101 { }`. Test t729. Found by an exercise on the friend's PC.
* **Docs (found by the review of the friend's side, every example compiled):** LIMITS.md (`int` is 32 bits; an x86-64 target exists but is slow; the ARM32 range of speed; the gaps: the depth of a pointer is not checked, a struct that holds memory needs `free`), LANGUAGE.md (the extensions, a duplicated loop, `ARCH` is `x64` on x86-64, `sizeof` prints `4 16 40 4`, `HELLO, JEX 10`, the CRC example prints `3421780262`, `(i64)p` for a pointer as a number, a struct with `free` is moved, `T[]` holds structs, the `device` example declares `ctrl`), lesson 04 (the real assembly of `add3`: 8 instructio

## 1.2.46.0
* **Fixed: `Thread::join` could sleep for ever** when the thread ended between the test of its word and the call of futex (the word was read twice; the second read was 0, so futex waited while the value was 0 and nobody woke it). Seen on x86-64 under qemu (`Jobs::run` with more threads than jobs hung in 3 runs of 4; `t525_jobs` failed one run in three), in principle possible on ARM64. The word is read once now. Test t717 (also in the x86-64 list).
* **Fixed:** the list of words (`jexcmp -words`, read by fcode to colour and complete) lacked `pool`, `alloc`, `free`, `Pool`, `#target`, `#start`, `#define`, `#!nostd`; the suite now checks it (`tools/wordscheck.py`). The suite also checks every relative link of the public documents (`tools/linkcheck.py`).
* **Added:** `simu86` 0.4.0 shows the memory map of the empty machine (`simu86 map`) and runs Windows programs.
* **Added: `Cpu::svc(n);`** in a `naked` function: the real instruction `svc #n`. In a `#target` program the plain `svc(n)` is a call of the shim of the runtime (so a kernel could not raise a system-call exception); `Cpu::svc(n)` is always the instruction. Test t716 (a kernel that sets `vbar_el1` and takes an `svc` exception; it ran on `simu86 boot` and printed `S`).
* **Added: `using stdlib::NAME;`** opens one function of the standard library alone (`using stdlib::alloc;`), and `using stdlib::cpu;` opens the processor words, as `using stdlib::mem;` already opened the memory words. A `using` inside a function closes at 

## 1.2.45.0
See the CHANGELOG of Jexcmp.

## 1.2.44.0
* **Added: `-nostd`** (also `#!nostd` or `#target bare` as one of the first lines of a file): the program is the language only, with no runtime and no library; `jout`, `String`, `arr`, `try` and `#import` are errors that say they need the standard library. A program of a few lines is under 1 KB. Tests t704 - t710. (The first step of the three layers core / stdlib / system, docs/design/42-cstd.md.)
* **Fixed (x86-64):** the table of Linux x86-64 lacked `SYS_JARIC_FRAME` and `SYS_JARIC_TOUCH`, so a program that imports `gamej` did not build with `-target x64`.
* **Fixed:** `g = text.split("\n");` into a global list (or any place that already exists) crashed with a segmentation fault in a small function (the tree lowering loaded the call as a place). Test t703.

## 1.2.43.0
* **Added (experimental): `jexcmp -target x64`** writes a program for Linux on x86-64 (ELF64; no libc). 348 of the 397 programs of the test suite that have an expected output give the same output on `qemu-x86_64` as on ARM64, and the compiler built for x86-64 builds the compiler with the same bytes as the native one. Works now: more than 8 arguments, `defer` (also when a `throw` unwinds), naked functions and named blocks, the atomic loops of the text path (jobs, tasks, threads), store-release / load-acquire, the vector operations mul / compare / ushl / sdot. Not yet: register allocation (slow code), the SIGSEGV message, ARM-only instructions written by hand (cls, flags, crc32 of the cpu library, ARM32 raw words). See docs/design/41-x86-64-backend.md.
* **Added:** the message of a stack that ran out is its own ("stack overflow ...", exit 139), apart from a null pointer ("segmentation fault ..."); the handler is now always installed with the signal information (also without `-d`). Test t702.
* **Added:** `Signal::watch / caught / ignore / restore` (std/sys.j): stop a program cleanly on Ctrl-C or `kill` (test t701).

## 1.2.42.0
* **Removed:** `str(x)` (write `stg(x)`). **Added:** the words of the machine (`OPEN_WRITE`, `SIG_TERM`, `ERR_NOENT` ...), plain names in `Sys`, `Term::raw_*`, the glossary and the learn hub. Details: the CHANGELOG of the Jexcmp repository.

## 1.2.41.14
* **Added:** a list after `return`: `return [a, b];`.

## 1.2.41.13
* **Fixed:** an imported file with a value in a text near its end did not compile; a `local` name took its word for the whole program.
* **Changed:** `jexcmp -update` works with `jurl`.

## 1.2.41.12
* **Changed:** the compiler is `jexcmp` in every message; sources are `.jex`; a missing library says `jex install NAME`.
* **Fixed:** the "library folder not found" message says what to do.

## 1.2.41.11
* **Fixed (please update):** a function that returned an array it had only been lent crashed (freed twice; all earlier releases).
* **Added:** `int[][]`, `String[][]`.

## 1.2.41.10
* **Updated (2026-12-01, same release):** the fcode extension of Jex: new snippets, words and run commands (use with fcode 0.9.0).
* **Fixed (a memory leak):** `T[] b = move(a);` and `int^ q = move(p);` free the memory with the new name.

## 1.2.41.9
* **Fixed (please update):** silent bugs of 1.2.41.4 - 1.2.41.8: a String pushed to an array after an `if`/`else` that sets a number could come out empty; an array element could be read wrong. `Regex` anchors and a crash.
* **Added:** `int[] a = [1, 2, 3];`, `Point p = {x: 1, y: 2};`, `fdiv`, `flt`. Faster counting loops.

## 1.2.41.8
* **Added:** `fnf` and `fnd`; the errors of a bad `for` head say how a good one looks.
