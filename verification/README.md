# 有限域契约验证

- 实现提交 `30e9a1ed3c5f76cb101f2d3008a0ec8d08618bd3`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为RAR4/RAR5 只读归档魔数识别与块链表扫描，列出安全条目并拒绝异常压缩比（防解压炸弹）与越界块。
- [独立判据及枚举](model.k) 生成 25 个观察值，期望为真的有 7 个，为假的有 18 个。
- 输入边界为覆盖 RAR4/RAR5 魔数、非法魔数、压缩比上限与块长度越界共 32 组样本。
- 契约文件 SHA-256 为 `599fee23fdcb920cc0db100b70c2961005f44a3b4a405aa73b650d1932af288a`。

## 结果

```text
states: 49 generated, 25 distinct, 0 left on queue, depth 2
actions (times enabled): Done=24 Evaluate=24
VERDICT: PASS
states: 51 generated, 26 distinct, 0 left on queue, depth 2
actions (times enabled): Done=25 Evaluate=25
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `            return 3;
        }
        if unpacked > packed * max_ratio {
            return 2;
        }
        entries += 1;` 改为 `            return 3;
        }
        if unpacked > packed * max_ratio + 10000 {
            return 2;
        }
        entries += 1;` 后，第 6 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
