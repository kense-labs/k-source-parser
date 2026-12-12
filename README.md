# k-source-parser

K 语言的解析组合子库。**实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

组合词元与字面量解析单条 let 绑定，值支持标识符、整数和字符串。失败不移动调用方偏移，返回字节范围。非完整 K 解析器。

## 使用

```k
import source_parser from "kense-labs/k-source-parser@main";
```

[实际接口](source_parser.k) · [端到端调用示例](tests/e2e.k) · [有限域验证与反例](verification/README.md)

```sh
k run tests/e2e.k
k run verification/model.k
```

验证域为4 类声明名称、4 类值和有无结尾分号组合。 [原始设计](DESIGN.md)、[接口提案](API.md)与[验收规划](ACCEPTANCE.md)用于追踪后续工作，未覆盖的能力不计为已实现。
