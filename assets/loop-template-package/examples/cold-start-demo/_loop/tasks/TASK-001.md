---
task_id: TASK-001
status: DONE
acceptance_ids:
  - AC-1
  - AC-2
  - AC-DELIVERY
attempt: 1
---

# Task: Create and verify the demo deliverable

## 目标

Create the demo artifact, build a separate clean delivery directory, and produce deterministic evidence for AC-1, AC-2, and AC-DELIVERY.

## 输入与依赖

- 输入：`PROJECT-CONTRACT.md` 中的 D-1、D-DELIVERY、AC-1、AC-2 和 AC-DELIVERY。
- 依赖：NONE。
- 当前未知问题：交付文件能否被创建并通过内容检查。

## 范围

- 允许修改：`DELIVERABLE.md`、`交付版/` 与 `_loop` 中的项目状态和证据文件。
- 不修改：模板包的其他项目和系统设置。
- 风险等级：LOW。
- 需要审批：NONE。

## 实施计划

1. 创建包含三个规定标题的 `DELIVERABLE.md`。
2. 按 `_loop/DELIVERY-MANIFEST.txt` 构建独立的 `交付版/`。
3. 从 `交付版/` 运行文件、标题、泄漏与边界检查。
4. 保存证据并同步验收矩阵和状态。

## 验收与证据

| 验收 ID | 检查 | 期望 | 证据路径 |
|---|---|---|---|
| AC-1 | `Test-Path -LiteralPath .\交付版\DELIVERABLE.md -PathType Leaf` | `True` | `_loop/evidence/EV-001-deliverable.md` |
| AC-2 | 对三个规定标题逐项执行精确匹配 | 三项全部存在 | `_loop/evidence/EV-001-deliverable.md` |
| AC-DELIVERY | 对 `交付版/` 执行白名单、控制面、路径与秘密扫描 | 仅含两个许可文件且扫描无命中 | `_loop/evidence/EV-002-delivery.md` |

## 尝试记录

| 尝试 | 假设 | 与上次相比的变化 | 动作 | 结果 | 新证据 |
|---:|---|---|---|---|---|
| 1 | 源工作区产物可通过白名单构建成独立客户交付目录 | FIRST | 创建文件、构建交付版并运行内容与边界检查 | PASS | `EV-001-deliverable.md`, `EV-002-delivery.md` |

## 完成出口

任务以 `DONE` 结束：AC-1、AC-2 和 AC-DELIVERY 均有最后一次相关变更之后生成的 `PASS` 证据。
