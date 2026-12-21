namespace source_parser;

import std;

// Bit 1: whitespace ( \n\t\r), Bit 2: letter (A-Z, a-z, _, >=128), Bit 4: digit (0-9)
let CCLASS: u8[256] = [
    0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 1, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 0, 0, 0, 0, 0, 0,
    0, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2,
    2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 0, 0, 0, 0, 2,
    0, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2,
    2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 0, 0, 0, 0, 0,
    2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2,
    2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2,
    2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2,
    2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2,
    2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2,
    2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2,
    2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2,
    2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2,
];

struct Decoder { seen: i64 = 0, start: i64 = 0, left: i64 = 0, low: u8 = 128, high: u8 = 191, failed: bool = false }
inline fn offset(d: Decoder&) -> i64 { return if d.failed || d.left > 0 { d.start } else { d.seen }; }
inline fn feed(d: Decoder&, s: const u8[:]) -> bool {
    if d.failed { return false; }
    for c in s {
        if d.left == 0 {
            d.start = d.seen;
            if c <= 127 {}
            else if c >= 194 && c <= 223 { d.left = 1; }
            else if c >= 224 && c <= 239 { d.left = 2; if c == 224 { d.low = 160; } if c == 237 { d.high = 159; } }
            else if c >= 240 && c <= 244 { d.left = 3; if c == 240 { d.low = 144; } if c == 244 { d.high = 143; } }
            else { d.failed = true; return false; }
        } else {
            if c < d.low || c > d.high { d.failed = true; return false; }
            d.left -= 1; d.low = 128; d.high = 191;
        }
        d.seen += 1;
    }
    return true;
}
inline fn finish(d: Decoder&) -> bool { if d.left != 0 { d.failed = true; } return !d.failed; }
inline fn valid(s: const u8[:]) -> bool { var d = Decoder { .. }; return feed(d, s) && finish(d); }

struct Token { kind: i64 = 0, start: i64 = 0, end: i64 = 0 }
inline fn letter(c: u8) -> bool { return (CCLASS[c as i64] & 2) != 0; }
fn next_token(s: const u8[:], at: i64, t: Token&) -> bool {
    let n = s.len;
    if at < 0 || at >= n || (s[at] & 192) == 128 { return false; }
    var i = at;
    loop {
        while i < n && (CCLASS[s[i] as i64] & 1) != 0 { i += 1; }
        if i >= n { return false; }
        if i + 1 >= n || s[i] != 47 || s[i + 1] != 47 { break; }
        i += 2;
        while i < n && s[i] != 10 { i += 1; }
    }
    let start = i; let first = s[i]; i += 1; var kind = 4; var has_high = first >= 128;
    let fc = CCLASS[first as i64];
    if (fc & 2) != 0 {
        kind = 1;
        while i < n { let c = s[i]; if (CCLASS[c as i64] & 6) == 0 { break; } if c >= 128 { has_high = true; } i += 1; }
    }
    else if (fc & 4) != 0 { kind = 2; while i < n && (CCLASS[s[i] as i64] & 4) != 0 { i += 1; } }
    else if first == 34 { kind = 3; var done = false;
        while i < n { let c = s[i]; i += 1; if c == 34 { done = true; break; }
            if c >= 128 { has_high = true; }
            if c == 10 || c == 13 { return false; } if c == 92 { if i >= n { return false; } if s[i] >= 128 { has_high = true; } i += 1; } }
        if !done { return false; } }
    else if first < 32 || first == 127 { return false; }
    if has_high && !valid(s[start..i]) { return false; }
    t = Token { kind, start, i }; return true;
}

struct Binding { name: Token = Token { .. }, value: Token = Token { .. }, end: i64 = 0 }
fn literal(text: const u8[:], pos: i64&, want: const u8[:]) -> bool {
    var t = Token { .. }; if !next_token(text, pos, t) || text[t.start..t.end] != want { return false; }
    pos = t.end; return true;
}
inline fn parse_rule(text: const u8[:], at: i64, b: Binding&) -> bool {
    var pos = at; var name = Token { .. }; var value = Token { .. };
    if !literal(text, pos, "let") || !next_token(text, pos, name) || name.kind != 1 { return false; }
    pos = name.end; if !literal(text, pos, "=") || !next_token(text, pos, value) || value.kind > 3 { return false; }
    pos = value.end; if !literal(text, pos, ";") { return false; }
    b = Binding { name, value, pos }; return true;
}
