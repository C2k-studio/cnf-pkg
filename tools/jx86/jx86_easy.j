// The parts that make jx86 easy to use: the words of the report (what kind each instruction is), building a .jex source first, the demo.

String kind_name(i64 k) {
    if k == 0 { return "read memory"; }
    if k == 1 { return "write memory"; }
    if k == 2 { return "add, subtract"; }
    if k == 3 { return "compare"; }
    if k == 4 { return "and, or, xor"; }
    if k == 5 { return "shift, bits"; }
    if k == 6 { return "multiply"; }
    if k == 7 { return "divide"; }
    if k == 8 { return "copy, constant"; }
    if k == 9 { return "address"; }
    if k == 10 { return "branch (if)"; }
    if k == 11 { return "jump"; }
    if k == 12 { return "call"; }
    if k == 13 { return "return"; }
    if k == 14 { return "system call"; }
    if k == 15 { return "choose (select)"; }
    if k == 16 { return "stack push, pop"; }
    if k == 17 { return "floating, vector"; }
    if k == 19 { return "nothing (nop)"; }
    return "other";
}

// the kind of an arm64 instruction word
i64 a64_kind(i64 insn) {
    i64 g = (insn >> 25) & 15;
    i64 rdz = 0;
    if (insn & 31) == 31 { rdz = 1; }
    if g == 10 || g == 11 {
        if (insn & 0xfc000000) == 0x94000000 { return 12; }
        if (insn & 0xfc000000) == 0x14000000 { return 11; }
        if (insn & 0xff000010) == 0x54000000 || (insn & 0x7e000000) == 0x34000000 || (insn & 0x7e000000) == 0x36000000 { return 10; }
        if (insn & 0xfffffc1f) == 0xd65f0000 { return 13; }
        if (insn & 0xfffffc1f) == 0xd63f0000 { return 12; }
        if (insn & 0xfffffc1f) == 0xd61f0000 { return 11; }
        if (insn & 0xffe0001f) == 0xd4000001 { return 14; }
        if insn == 0xd503201f { return 19; }
        return 18;
    }
    if g == 8 || g == 9 {
        if (insn & 0x1f000000) == 0x11000000 { if rdz == 1 && ((insn >> 29) & 1) == 1 { return 3; } return 2; }
        if (insn & 0x1f800000) == 0x12800000 { return 8; }
        if (insn & 0x1f800000) == 0x12000000 { return 4; }
        if (insn & 0x1f800000) == 0x13000000 || (insn & 0x1f800000) == 0x13800000 { return 5; }
        if (insn & 0x1f000000) == 0x10000000 { return 9; }
        return 18;
    }
    if g == 5 || g == 13 {
        if (insn & 0x1f000000) == 0x0b000000 { if rdz == 1 && ((insn >> 29) & 1) == 1 { return 3; } return 2; }
        if (insn & 0x1f000000) == 0x0a000000 { if ((insn >> 29) & 3) == 1 && ((insn >> 5) & 31) == 31 { return 8; } return 4; }
        if (insn & 0x1f000000) == 0x1b000000 { return 6; }
        if (insn & 0x5fe00000) == 0x1ac00000 { i64 op = (insn >> 10) & 63; if op == 2 || op == 3 { return 7; } return 5; }
        if (insn & 0x1fe00000) == 0x1a800000 { return 15; }
        if (insn & 0x1fe00000) == 0x1a400000 { return 3; }
        return 18;
    }
    if g == 4 || g == 6 || g == 12 || g == 14 {
        if ((insn >> 26) & 1) == 1 { return 17; }
        if (insn & 0x3b000000) == 0x18000000 { return 0; }
        if (insn & 0x3a000000) == 0x28000000 { if ((insn >> 22) & 1) == 1 { return 0; } return 1; }
        if ((insn >> 22) & 3) == 0 { return 1; }
        return 0;
    }
    return 17;
}

// the kind of an x86-64 opcode (the table index of ops[]: 0..255, 256 + the second byte after 0F); a move is "copy" when the
// opcode alone cannot say whether memory is read or written
i64 x86_kind(i64 k) {
    if k >= 256 {
        i64 b = k - 256;
        if b >= 0x80 && b <= 0x8f { return 10; }
        if b >= 0x40 && b <= 0x4f { return 15; }
        if b >= 0x90 && b <= 0x9f { return 15; }
        if b == 0x05 { return 14; }
        if b == 0xaf { return 6; }
        if b == 0xb6 || b == 0xb7 || b == 0xbe || b == 0xbf { return 8; }
        if b >= 0x10 && b <= 0x7f { return 17; }
        if b >= 0xd0 { return 17; }
        return 18;
    }
    if k >= 0x38 && k <= 0x3d { return 3; }
    if k == 0x84 || k == 0x85 { return 3; }
    if k < 0x40 { i64 g = k >> 3; if g == 1 || g == 4 || g == 6 { return 4; } return 2; }
    if k >= 0x80 && k <= 0x83 { return 2; }
    if k >= 0x50 && k <= 0x5f || k == 0x68 || k == 0x6a || k == 0xc9 { return 16; }
    if k >= 0x70 && k <= 0x7f { return 10; }
    if k == 0x88 || k == 0x89 || k == 0xc6 || k == 0xc7 || k == 0x8a || k == 0x8b || k == 0x63 || k >= 0xb0 && k <= 0xbf { return 8; }
    if k == 0x8d { return 9; }
    if k == 0xe8 { return 12; }
    if k == 0xe9 || k == 0xeb { return 11; }
    if k == 0xc3 || k == 0xc2 { return 13; }
    if k == 0xc0 || k == 0xc1 || k >= 0xd0 && k <= 0xd3 { return 5; }
    if k == 0x69 || k == 0x6b || k == 0xf6 || k == 0xf7 { return 6; }
    return 18;
}

String temp_folder() {
    switch Env::get("TMPDIR") {
        Option::Some(t): { if t.len > 0 { return t + ""; } }
        Option::None: { }
    }
    return ".";
}

// build a .jex source with the compiler; the name of the program, or "" when it does not build
String build_jex(String src) {
    String out = temp_folder() + "/jx86_prog_" + stg(Time::now_ms());
    String[] a = arr(4);
    a.push(src + "");
    a.push("-o");
    a.push(out + "");
    Result<i64, Error> pr = Proc::run("jexcmp", a);
    if pr.is_err() { jerr << "jx86: to run a .jex file the compiler is needed: cnf install jexcmp\n"; return ""; }
    if pr.take() != 0 { return ""; }
    bool there = Fs::exists(out + "");
    if !there { return ""; }
    return out;
}

String demo_source() {
    return "// the demo of jx86: add the numbers of the primes below 2000\n#import <stdlib>\n\nbool prime(int n) {\n    int d = 2;\n    while d * d <= n { if n % d == 0 { return false; } d += 1; }\n    return n > 1;\n}\n\nfnv main() {\n    int sum = 0;\n    for n in 0..2000 { if prime(n) { sum += n; } }\n    jout << \"sum of the primes below 2000: \" << sum << \"\\n\";\n}\n";
}
