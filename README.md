# k-distributed-election

K0782 · 领导者选举 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按任期、投票资格和日志新旧判定单节点投票。新任期即使因日志落后拒绝也清除旧票，同一任期只允许对原候选者重放。record_vote 对可信目录下单写者的选票文件执行原子替换并核对已有快照，恢复时检查 CRC。未证明多写者安全、断电持久性、集群活性或完整 Raft。

## 使用与验证

在消费项目运行 `k add kense-labs/k-distributed-election` 和 `k lock`，然后在源码中使用 `import distributed_election;`。

[实现](distributed_election.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

三个请求任期、四种已有票、三名候选者、五种日志位置和两种资格。检查投票结果、任期和候选人。另测重启、旧快照、存储失败、重复请求及损坏文件。文件系统不在模型中。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
