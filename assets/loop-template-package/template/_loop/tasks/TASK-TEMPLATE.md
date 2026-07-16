---
task_id: TASK-{{REQUIRED: NNN}}
status: READY
acceptance_ids:
  - AC-{{REQUIRED: N}}
attempt: 0
---

# Task: {{REQUIRED: one observable goal}}

## 目标

{{REQUIRED: one independently verifiable outcome}}

## 输入与依赖

- 输入：{{REQUIRED: exact files, data, or request}}
- 依赖：{{REQUIRED: prior task, external condition, or NONE}}
- 当前未知问题：{{REQUIRED: one question this task resolves}}

## 范围

- 允许修改：{{REQUIRED: exact paths or bounded area}}
- 不修改：{{REQUIRED: adjacent or protected areas}}
- 风险等级：{{REQUIRED: LOW, MEDIUM, or HIGH}}
- 需要审批：{{REQUIRED: exact action or NONE}}

## 实施计划

1. {{REQUIRED: smallest action}}
2. {{REQUIRED: immediate verification}}
3. {{REQUIRED: state/evidence update}}

## 验收与证据

| 验收 ID | 检查 | 期望 | 证据路径 |
|---|---|---|---|
| AC-{{REQUIRED: N}} | {{REQUIRED: deterministic check}} | {{REQUIRED: binary expected result}} | `_loop/evidence/{{REQUIRED: file}}` |

## 尝试记录

| 尝试 | 假设 | 与上次相比的变化 | 动作 | 结果 | 新证据 |
|---:|---|---|---|---|---|
| 1 | {{REQUIRED: falsifiable hypothesis}} | FIRST | {{REQUIRED: action}} | PENDING | NONE |

## 完成出口

- `DONE`：本任务对应验收项已有最新 `PASS` 证据。
- `BLOCKED`：缺少无法安全推断的外部条件。
- `WAITING_APPROVAL`：下一步触发风险闸门。
- `BUDGET_EXHAUSTED`：达到本任务硬上限或无法提出新策略。
