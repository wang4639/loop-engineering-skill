---
state_version: 1
project_state: INTAKE
loop_mode: GOAL
active_task: NONE
last_updated: "{{REQUIRED: ISO-8601 timestamp}}"
---

# Loop State

## 1. 当前目标

{{REQUIRED: current project outcome in one sentence}}

## 2. 当前任务

- 任务文件：{{REQUIRED: `_loop/tasks/TASK-NNN.md` or NONE}}
- 本轮假设/增量：{{REQUIRED: one testable hypothesis or deliverable increment}}
- 下一步最小动作：{{REQUIRED: exactly one action}}
- 预期新增证据：{{REQUIRED: evidence path or observable result}}

## 3. 预算账本

| 指标 | 已使用 | 上限 | 剩余/状态 |
|---|---:|---:|---|
| 项目轮次 | 0 | 12 | 12 |
| 当前任务尝试 | 0 | 3 | 3 |
| 同一错误连续出现 | 0 | 2 | OK |
| 连续无进展轮次 | 0 | 2 | OK |
| 主模型调用 | 0 | {{REQUIRED: integer or UNAVAILABLE}} | {{REQUIRED: value or UNAVAILABLE}} |
| 墙钟时间 | 0 | {{REQUIRED: duration}} | {{REQUIRED: value}} |

## 4. 最近一轮

- Observe：{{REQUIRED: minimal context read}}
- Decide：{{REQUIRED: why this action}}
- Act：{{REQUIRED: action actually performed}}
- Verify：{{REQUIRED: command/check and result}}
- Evidence delta：{{REQUIRED: new evidence or NONE}}
- Failure fingerprint：{{REQUIRED: normalized error or NONE}}
- Route：{{REQUIRED: next state and reason}}

## 5. 验收进度

| 验收 ID | 状态 | 最新证据 | 是否新鲜 |
|---|---|---|---|
| AC-1 | PENDING | NONE | NO |
| AC-DELIVERY | PENDING | NONE | NO |

## 6. 客户交付

- 交付目录：{{REQUIRED: exact path}}
- 允许清单：`_loop/DELIVERY-MANIFEST.txt`
- 构建状态：{{REQUIRED: NOT_BUILT, BUILT, or VERIFIED}}
- 产品验证：{{REQUIRED: command and result or NOT_RUN}}
- 泄漏扫描：{{REQUIRED: command and result or NOT_RUN}}

## 7. 已完成

- {{REQUIRED: verified work or NONE}}

## 8. 阻塞与风险

- 阻塞：{{REQUIRED: blocker or NONE}}
- 待批准动作：{{REQUIRED: exact risky action or NONE}}
- 未解决失败：{{REQUIRED: failure or NONE}}

## 9. 候选后续任务

- {{REQUIRED: discovered non-blocking work or NONE}}

## 10. 状态历史

| 时间 | 从 | 到 | 原因 | 证据/决定 |
|---|---|---|---|---|
| {{REQUIRED: timestamp}} | NONE | INTAKE | 模板初始化 | `PROJECT-CONTRACT.md` |
