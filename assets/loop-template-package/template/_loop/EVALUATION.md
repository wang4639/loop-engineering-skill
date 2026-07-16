---
evaluation_version: 1
evaluation_status: NOT_READY
last_evaluated: "{{REQUIRED: ISO-8601 timestamp or NEVER}}"
---

# Evaluation Plan and Evidence Matrix

## 1. 验收原则

- 验收标准在执行前定义，并与 `PROJECT-CONTRACT.md` 的验收 ID 一一对应。
- 自动化、确定性的外部检查优先于模型自评。
- 每项证据必须可复查，且晚于最后一次影响该条件的变更。
- `SKIP` 只有在项目契约明确允许且记录原因时合法；否则视为未通过。

## 2. 验收矩阵

| 验收 ID | 可观察条件 | 验证命令/方法 | 期望结果 | 最新结果 | 证据 | 证据时间 | 人工审批 |
|---|---|---|---|---|---|---|---|
| AC-1 | {{REQUIRED: condition}} | {{REQUIRED: deterministic check}} | {{REQUIRED: expected result}} | PENDING | NONE | NEVER | NO |
| AC-DELIVERY | 独立客户交付目录存在、产品在目录内验证通过且固定禁入项为零 | `_loop/DELIVERY.md` 规定的构建与验证命令 | 产品成功签名且泄漏计数为 0 | PENDING | NONE | NEVER | NO |

合法结果：`PENDING`、`PASS`、`FAIL`、经契约允许的 `SKIP`。

## 3. 分层验证

按适用性执行：

1. 最窄相关检查：当前变更直接对应的测试或内容检查；
2. 集成检查：相邻模块、链接、构建或数据流；
3. 全量回归：项目已有测试、lint、类型检查或发布前检查；
4. 交付检查：文件、启动说明、可访问性和用户可用路径；
5. 独立交付检查：从客户交付目录运行产品验证和控制面/凭据/生成物泄漏扫描；
6. 独立审查：从验收者视角寻找漏项、伪阳性和范围漂移。

## 4. 证据新鲜度

任何影响交付物的变更都会使相关验收证据失效。失效项恢复为 `PENDING`，重新运行后才能 `PASS`。证据文件保存到 [`evidence/`](evidence/)。

## 5. 最终审计

- [ ] 所有交付物均存在且位于契约指定位置。
- [ ] 独立客户交付目录已经构建，且不是源工作区。
- [ ] `AC-DELIVERY` 已从交付目录内的实际验证与泄漏扫描获得 `PASS`。
- [ ] 每个验收 ID 均为 `PASS` 或经批准的 `SKIP`。
- [ ] 每项证据晚于最后一次相关变更。
- [ ] 没有隐藏的失败、阻塞、警告或未经批准的范围变化。
- [ ] 运行、使用和交付说明与实际结果一致。
- [ ] `LOOP-STATE.md`、任务卡与本文件状态一致。

全部勾选后，将 `evaluation_status` 改为 `PASSED`；否则不得把项目设为 `COMPLETE`。
