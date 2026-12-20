# k-kv-lmdb

K0623 · 映射存储适配 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

LMDB 风格多版本快照只读事务，按提交事务号 txid 读取历史版本，后续写入不污染旧快照视图。

## 架构与安装

根门面 [`kv_lmdb.k`](kv_lmdb.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import kv_lmdb;`：

```sh
k add kense-labs/k-kv-lmdb --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](kv_lmdb.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：快照事务号 0..4 与键 0..3 及两次覆盖提交历史共 40 组读事务。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
