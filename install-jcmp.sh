#!/bin/sh
# install-jcmp.sh -- jcmp was the old name of the compiler jexcmp: this installs jexcmp (kept so that old addresses still work).
#   curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install-jexcmp.sh | sh
set -eu
RAW="${JCMPTOOLS_RAW:-https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main}"
echo "jcmp is called jexcmp now"
if command -v curl >/dev/null 2>&1; then curl -fsSL "$RAW/install.sh" | sh -s -- jexcmp "$@"; else wget -qO- "$RAW/install.sh" | sh -s -- jexcmp "$@"; fi
