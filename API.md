# 只读解包接口草案

建议导入名为 `archive_rar`。以下为讨论用伪签名，未承诺 K ABI。

```text
list_entries(buf: const u8[:], max_ratio: i64, out: RarListing&) -> i64
find_entry(buf: const u8[:], target_name: const u8[:], max_ratio: i64, out_packed: i64&, out_unpacked: i64&) -> i64
total_packed(buf: const u8[:], max_ratio: i64, out_packed: i64&) -> i64
detect_version(buf: const u8[:]) -> i64
is_rar(buf: const u8[:]) -> bool
rar_diagnostic(rc: i64) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 归档输入与资源预算，首个夹具使用「为只读解包构造最小有效归档输入与资源预算，调用 list_entries。对照组覆盖空文件、嵌套目录与大块数据」 |
| 成功 | 返回数据块与元信息，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。损坏数据或超过额度时停止 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
