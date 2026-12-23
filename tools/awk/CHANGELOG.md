# awk changelog

## 0.1.0
- New tool (awk.jex: lex, the parser (parse_expr .. parse_stmt, parse_program), ev, exec, call_builtin, do_format, exact_round). 105 programs give the same output and exit code as gawk 5.4.1 (test_awk.py). Not done: functions of your own, ENVIRON, RS longer than one character.
