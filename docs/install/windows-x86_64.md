# Install on a Windows PC

For: a person with a Windows PC. **The tools are not built for this platform yet:** `install.sh` stops with "the tools are made for Linux ARM64". The compiler `jexcmp` has an x86-64 target and the catalog will get packages for it through the recipes of `cnf` (`cnf build --recipe FILE`); until a package is released, build a tool from its source with `jexcmp` (see [building a tool](../BUILD.md)).

Windows: only the correctness checks of the compiler run there for now.
