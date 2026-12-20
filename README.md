# k-distributed-election

K0782 · 领导者选举 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按任期、投票资格和日志新旧判定单节点投票。新任期即使因日志落后拒绝也清除旧票，同一任期只允许对原候选者重放。record_vote 对可信目录下单写者的选票文件执行原子替换并核对已有快照，恢复时检查 CRC。未证明多写者安全、断电持久性、集群活性或完整 Raft。

## 架构与安装

根门面 [`distributed_election.k`](distributed_election.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import distributed_election;`：

```sh
k add kense-labs/k-distributed-election --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](distributed_election.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：三个请求任期、四种已有票、三名候选者、五种日志位置和两种资格。检查投票结果、任期和候选人。另测重启、旧快照、存储失败、重复请求及损坏文件。文件系统不在模型中。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
