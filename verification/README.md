# 有限域契约验证

- 实现提交 `cc4ef8aa9a9a6e159b47fa96034414056bc69748`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为有界拉取式异步迭代流，关闭生产端后仍按 FIFO 排空全部已缓冲元素，仅当流关闭且队列为空时返回 EOF。
- [独立判据及枚举](model.k) 生成 17 个观察值，期望为真的有 13 个，为假的有 4 个。
- 输入边界为流开/关状态与缓冲长度 0..3 的全组合，核对先排空后 EOF、开且空返回 pending 与 FIFO 顺序。
- 契约文件 SHA-256 为 `95858230dd20b3dc420f790ecbe5ad5488ac9d98fad8c22b1540c8d1eee0a069`。

## 结果

```text
states: 33 generated, 17 distinct, 0 left on queue, depth 2
actions (times enabled): Done=16 Evaluate=16
VERDICT: PASS
states: 35 generated, 18 distinct, 0 left on queue, depth 2
actions (times enabled): Done=17 Evaluate=17
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `inline fn next_item(st: AsyncStream&, out_val: i64&) -> i64 {
    out_val = 0;
    if st.len == 0 {
        return if st.closed { 2 } else { 3 };` 改为 `inline fn next_item(st: AsyncStream&, out_val: i64&) -> i64 {
    out_val = 0;
    if st.closed {
        return if st.closed { 2 } else { 3 };` 后，第 0 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
