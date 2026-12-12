import std;
import source_parser from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let names = ["x", "中文", "9", "="]; let values = ["3", "x", "\"a\"", "+"]; for i in 32 {
        let s = str("let ", names[i / 4 % 4], " = ", values[i % 4], if i < 16 { ";" } else { "" }); var b = source_parser::Binding { .. }; let ok = source_parser::parse_rule(s, 0, b);
        law(i, i < 8 && i % 4 < 3, ok, if ok { b.end == s.len && s[b.value.start..b.value.end] == values[i % 4] } else { b.end == 0 }); }
}
