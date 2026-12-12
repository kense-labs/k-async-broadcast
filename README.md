# k-async-broadcast

K0146 · 广播通道 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

基于 K 标准异步通道的单发布者广播，每个订阅者独立缓冲 i64 值，最多 64 个订阅。发送前检查所有订阅者容量，满时全部拒绝。所有者负责串行订阅、发布和关闭，读者可并发等待。未覆盖多发布者、底层通道运行时错误后的部分交付或任意调度。

## 使用与验证

在消费项目运行 `k add kense-labs/k-async-broadcast` 和 `k lock`，然后在源码中使用 `import async_broadcast;`。

[实现](async_broadcast.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

两个订阅者容量各 1–3，枚举五步发布或读取首个订阅者的全部序列，以独立消息序列和游标核对返回、顺序、背压与残留。端到端另测两个异步等待者、超时取消后再次接收、退订和关闭。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
