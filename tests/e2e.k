import std;
import source_parser from "..";

fn main() {
    let text = "let 中文 = 1; let x = \"a\";"; var b = source_parser::Binding { .. };
    assert(source_parser::parse_rule(text, 0, b) && text[b.name.start..b.name.end] == "中文");
    assert(source_parser::parse_rule(text, b.end, b) && b.value.kind == 3);
    assert(!source_parser::parse_rule("let x = ;", 0, b) && b.end == text.len);
    assert(source_parser::parse_rule("// comment\nlet a = \"😀\";", 0, b) && !source_parser::parse_rule("\x01", 0, b));
    print("E2E OK");
}
