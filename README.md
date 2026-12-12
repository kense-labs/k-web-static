# k-web-static

K0445 · 静态文件服务 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按固定 URL 前缀从可信稳定目录读取单个常规文件，忽略查询、逐段解码百分号、拒绝隐藏路径和符号链接，最多 64 MiB，错误保留旧输出。检查和打开并非原子操作，目录不可由不可信写者并发更改。无目录浏览、索引回退或预压缩协商。

## 使用与验证

在消费项目运行 `k add kense-labs/k-web-static` 和 `k lock`，然后在源码中使用 `import web_static;`。

[实现](web_static.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

两段各 13 个路径样本，三种前缀或查询模式，独立核对解码和失败保留。临时目录实测二进制内容、编码空格、符号链接、空文件、限额和目录清理。文件系统竞态不在模型内。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
