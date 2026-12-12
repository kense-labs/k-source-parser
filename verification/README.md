# 有限域契约验证

- 实现提交 `6f835b7f58f4ea65b478e43cd4de0b904641bcdf`，工具 `k v0.2.2-1-gad64ed9-dirty (runtime 2f7840622c2e)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为组合词元与字面量解析单条 let 绑定，值支持标识符、整数和字符串。失败不移动调用方偏移，返回字节范围。非完整 K 解析器。
- [独立判据及枚举](model.k) 生成 32 个观察值，期望为真的有 6 个，为假的有 26 个。
- 输入边界为4 类声明名称、4 类值和有无结尾分号组合。
- 契约文件 SHA-256 为 `e7ec47a5cea8cb84386cb09416dfebfc49ae7d43122bd24b63cac98da8660467`。

## 结果

```text
states: 63 generated, 32 distinct, 0 left on queue, depth 2
actions (times enabled): Done=31 Evaluate=31
VERDICT: PASS
states: 65 generated, 33 distinct, 0 left on queue, depth 2
actions (times enabled): Done=32 Evaluate=32
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    if !literal(text, pos, "let") || !next_token(text, pos, name) || name.kind != 1 { return false; }` 改为 `    if !literal(text, pos, "let") || !next_token(text, pos, name) || name.kind != 2 { return false; }` 后，第 0 号观察值出现反例。预期 1，实际 0，后置条件 1。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
