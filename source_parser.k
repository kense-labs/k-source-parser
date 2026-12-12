namespace source_parser;

import std;

struct Decoder { seen: i64 = 0, start: i64 = 0, left: i64 = 0, low: u8 = 128, high: u8 = 191, failed: bool = false }
fn offset(d: Decoder&) -> i64 { return if d.failed || d.left > 0 { d.start } else { d.seen }; }
fn feed(d: Decoder&, s: const u8[:]) -> bool {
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
fn finish(d: Decoder&) -> bool { if d.left != 0 { d.failed = true; } return !d.failed; }
fn valid(s: const u8[:]) -> bool { var d = Decoder { .. }; return feed(d, s) && finish(d); }

struct Token { kind: i64 = 0, start: i64 = 0, end: i64 = 0 }
fn letter(c: u8) -> bool { return ascii::is_alpha(c) || c == 95 || c >= 128; }
fn next_token(s: const u8[:], at: i64, t: Token&) -> bool {
    if at < 0 || at >= s.len || (s[at] & 192) == 128 { return false; }
    var i = at;
    loop {
        while i < s.len && contains(" \n\t\r", s[i]) { i += 1; }
        if i >= s.len { return false; }
        if !starts_with(s[i..], "//") { break; }
        while i < s.len && s[i] != 10 { i += 1; } }
    let start = i; let first = s[i]; i += 1; var kind = 4;
    if letter(first) { kind = 1; while i < s.len && (letter(s[i]) || ascii::is_digit(s[i])) { i += 1; } }
    else if ascii::is_digit(first) { kind = 2; while i < s.len && ascii::is_digit(s[i]) { i += 1; } }
    else if first == 34 { kind = 3; var done = false;
        while i < s.len { let c = s[i]; i += 1; if c == 34 { done = true; break; }
            if c == 10 || c == 13 { return false; } if c == 92 { if i >= s.len { return false; } i += 1; } }
        if !done { return false; } }
    else if first < 32 || first == 127 { return false; }
    if !valid(s[start..i]) { return false; } t = Token { kind, start, i }; return true;
}

struct Binding { name: Token = Token { .. }, value: Token = Token { .. }, end: i64 = 0 }
fn literal(text: const u8[:], pos: i64&, want: const u8[:]) -> bool {
    var t = Token { .. }; if !next_token(text, pos, t) || text[t.start..t.end] != want { return false; }
    pos = t.end; return true;
}
fn parse_rule(text: const u8[:], at: i64, b: Binding&) -> bool {
    var pos = at; var name = Token { .. }; var value = Token { .. };
    if !literal(text, pos, "let") || !next_token(text, pos, name) || name.kind != 1 { return false; }
    pos = name.end; if !literal(text, pos, "=") || !next_token(text, pos, value) || value.kind > 3 { return false; }
    pos = value.end; if !literal(text, pos, ";") { return false; }
    b = Binding { name, value, pos }; return true;
}
