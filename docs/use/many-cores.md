# Using many cores

For: a person who builds or runs heavy work. Assumes `makej` and `jexcmp`.

* **Building:** `makej -j 8` builds up to 8 things at once (the default is the number of cores); a target starts as soon as what it needs is done. `makej -j 1` is one by one.
* **Running:** `#multithread` on the line before a `for i in a..b` loop splits the range over all cores (no `break` / `return` inside); threads and atomics are in the language (`Atomic::`, `Thread`).
* **The compiler itself** works on one core today (it compiles itself in about 2.4 s). Its `-cache DIR` keeps the code of functions that did not change, so a second build is much faster. A parallel code generator is on the plan.
* **Speed of the code:** `jexcmp` makes native code; loops get their test at the bottom, values stay in registers, SIMD vectors (`vec`, `Simd`) use the NEON units.
