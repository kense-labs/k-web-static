# k-web-static

K0445 · 静态文件服务 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按固定 URL 前缀从可信稳定目录读取单个常规文件，忽略查询、逐段解码百分号、拒绝隐藏路径和符号链接，最多 64 MiB，错误保留旧输出。检查和打开并非原子操作，目录不可由不可信写者并发更改。无目录浏览、索引回退或预压缩协商。

## 架构与安装

公开接口与实现位于 [`web_static.k`](web_static.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import web_static;`：

```sh
k add kense-labs/k-web-static --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](web_static.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：两段各 13 个路径样本，三种前缀或查询模式，独立核对解码和失败保留。临时目录实测二进制内容、编码空格、符号链接、空文件、限额和目录清理。文件系统竞态不在模型内。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
