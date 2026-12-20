# k-async-broadcast

K0146 · 广播通道 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

基于 K 标准异步通道的单发布者广播，每个订阅者独立缓冲 i64 值，最多 64 个订阅。发送前检查所有订阅者容量，满时全部拒绝。所有者负责串行订阅、发布和关闭，读者可并发等待。未覆盖多发布者、底层通道运行时错误后的部分交付或任意调度。

## 架构与安装

公开接口与实现位于 [`async_broadcast.k`](async_broadcast.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import async_broadcast;`：

```sh
k add kense-labs/k-async-broadcast --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](async_broadcast.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：两个订阅者容量各 1–3，枚举五步发布或读取首个订阅者的全部序列，以独立消息序列和游标核对返回、顺序、背压与残留。端到端另测两个异步等待者、超时取消后再次接收、退订和关闭。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
