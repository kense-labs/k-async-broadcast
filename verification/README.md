# 有限域契约验证

- 实现提交 `4340cfa18fc821ea2dd94b6cb63d9b5ba0eec244`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为基于 K 标准异步通道的单发布者广播，每个订阅者独立缓冲 i64 值，最多 64 个订阅。发送前检查所有订阅者容量，满时全部拒绝。所有者负责串行订阅、发布和关闭，读者可并发等待。未覆盖多发布者、底层通道运行时错误后的部分交付或任意调度。
- [独立判据及枚举](model.k) 生成 288 个观察值，期望为真的有 118 个，为假的有 170 个。
- 输入边界为两个订阅者容量各 1–3，枚举五步发布或读取首个订阅者的全部序列，以独立消息序列和游标核对返回、顺序、背压与残留。端到端另测两个异步等待者、超时取消后再次接收、退订和关闭。
- 契约文件 SHA-256 为 `547046ab9f18d63ed0dbe5f63403d1b369fb969f4cb8291917950f2f2f9de9c9`。

## 结果

```text
states: 575 generated, 288 distinct, 0 left on queue, depth 2
actions (times enabled): Done=287 Evaluate=287
VERDICT: PASS
states: 577 generated, 289 distinct, 0 left on queue, depth 2
actions (times enabled): Done=288 Evaluate=288
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `channel::len(ch) >= channel::capacity(ch)` 改为 `channel::len(ch) > channel::capacity(ch)` 后，第 2 号观察值出现反例。预期 0，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
