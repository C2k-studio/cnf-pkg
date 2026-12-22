# cnf completion bash: the script completes a tool from its --words (a fake tool with known words; the expected lists are written by hand)
E=$1; T=$(mktemp -d); cp "$E" "$T/cnf"
printf '#!/bin/sh\nprintf "# fake 1\\ncmd   alpha  one\\ncmd   beta  two\\nflag  alpha -x --long\\n"\n' > "$T/fake"; chmod +x "$T/fake"
[ "$("$T/cnf" completion fish 2>/dev/null; echo $?)" = 2 ] || { echo "completion: fish must exit 2"; exit 1; }
"$T/cnf" completion bash | bash -n || { echo "completion: bash syntax"; exit 1; }
got=$(PATH="$T:$PATH" bash -c 'source <(cnf completion bash); COMP_WORDS=(fake ""); COMP_CWORD=1; _jex_complete; echo "${COMPREPLY[@]}"; COMP_WORDS=(fake alpha -); COMP_CWORD=2; _jex_complete; echo "${COMPREPLY[@]}"')
[ "$got" = "alpha beta
-x --long" ] || { echo "completion: got [$got]"; exit 1; }
rm -rf "$T"; echo "completion ok"
