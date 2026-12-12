# 有限域契约验证

- 实现提交 `c07df93adc46d6f0d1f91342eca6e8c4110ae99c`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为按任期、投票资格和日志新旧判定单节点投票。新任期即使因日志落后拒绝也清除旧票，同一任期只允许对原候选者重放。record_vote 对可信目录下单写者的选票文件执行原子替换并核对已有快照，恢复时检查 CRC。未证明多写者安全、断电持久性、集群活性或完整 Raft。
- [独立判据及枚举](model.k) 生成 360 个观察值，期望为真的有 54 个，为假的有 306 个。
- 输入边界为三个请求任期、四种已有票、三名候选者、五种日志位置和两种资格。检查投票结果、任期和候选人。另测重启、旧快照、存储失败、重复请求及损坏文件。文件系统不在模型中。
- 契约文件 SHA-256 为 `d8fcd88ae6a6dbd2169c46283cf34264234635f87160e73116b7436837e6feee`。

## 结果

```text
states: 719 generated, 360 distinct, 0 left on queue, depth 2
actions (times enabled): Done=359 Evaluate=359
VERDICT: PASS
states: 721 generated, 361 distinct, 0 left on queue, depth 2
actions (times enabled): Done=360 Evaluate=360
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `req.last_index < local_index` 改为 `req.last_index <= local_index` 后，第 125 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
