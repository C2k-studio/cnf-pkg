#!/bin/sh
# install-mailcli.sh -- install mailcli only (the same as  install.sh mailcli):
#   curl -fsSL https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main/install-mailcli.sh | sh
#   (options after `sh -s --`:  --dir DIR   --version X.Y.Z)
set -eu
RAW="${JCMPTOOLS_RAW:-https://raw.githubusercontent.com/C2k-studio/cnf-pkg/main}"
if command -v curl >/dev/null 2>&1; then curl -fsSL "$RAW/install.sh" | sh -s -- mailcli "$@"; else wget -qO- "$RAW/install.sh" | sh -s -- mailcli "$@"; fi
