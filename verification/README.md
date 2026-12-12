# 有限域契约验证

- 实现提交 `8385d33461af85a8a1048d1e659ee57d20ccec6e`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为按固定 URL 前缀从可信稳定目录读取单个常规文件，忽略查询、逐段解码百分号、拒绝隐藏路径和符号链接，最多 64 MiB，错误保留旧输出。检查和打开并非原子操作，目录不可由不可信写者并发更改。无目录浏览、索引回退或预压缩协商。
- [独立判据及枚举](model.k) 生成 507 个观察值，期望为真的有 50 个，为假的有 457 个。
- 输入边界为两段各 13 个路径样本，三种前缀或查询模式，独立核对解码和失败保留。临时目录实测二进制内容、编码空格、符号链接、空文件、限额和目录清理。文件系统竞态不在模型内。
- 契约文件 SHA-256 为 `89723cfd43226595f6e8626570222b093d47bb19242749653597bc4f28ffa1ee`。

## 结果

```text
states: 1013 generated, 507 distinct, 0 left on queue, depth 2
actions (times enabled): Done=506 Evaluate=506
VERDICT: PASS
states: 1015 generated, 508 distinct, 0 left on queue, depth 2
actions (times enabled): Done=507 Evaluate=507
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `ch == 92` 改为 `ch == 91` 后，第 30 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
