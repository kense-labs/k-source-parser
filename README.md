# k-source-parser

K0902 · 解析组合子 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

组合词元与字面量解析单条 let 绑定，值支持标识符、整数和字符串。失败不移动调用方偏移，返回字节范围。非完整 K 解析器。

## 架构与安装

公开接口与实现位于 [`source_parser.k`](source_parser.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import source_parser;`：

```sh
k add kense-labs/k-source-parser --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](source_parser.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：4 类声明名称、4 类值和有无结尾分号组合。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
