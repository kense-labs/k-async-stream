# k-async-stream

K0155 · 异步迭代流 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

有界拉取式异步迭代流，关闭生产端后仍按 FIFO 排空全部已缓冲元素，仅当流关闭且队列为空时返回 EOF。

## 架构与安装

根门面 [`async_stream.k`](async_stream.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import async_stream;`：

```sh
k add kense-labs/k-async-stream --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](async_stream.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：流开/关状态与缓冲长度 0..3 的全组合，核对先排空后 EOF、开且空返回 pending 与 FIFO 顺序。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
