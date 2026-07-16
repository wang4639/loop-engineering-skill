---
contract_version: 1
contract_status: DRAFT
project_id: "{{REQUIRED: stable project identifier}}"
loop_mode: GOAL
owner: "{{REQUIRED: human owner or role}}"
source_workspace: "."
delivery_root: "{{REQUIRED: separate clean delivery directory}}"
delivery_verify_command: "{{REQUIRED: exact command run from delivery root}}"
---

# Project Contract

## 1. 项目身份

- 项目名称：{{REQUIRED: project name}}
- 一句话目标：{{REQUIRED: observable outcome}}
- 用户/受众：{{REQUIRED: target user}}
- 当前阶段：{{REQUIRED: greenfield, existing, repair, research, or delivery}}

## 2. 交付物

| ID | 交付物 | 位置/形式 | 必须具备 | 不包含 |
|---|---|---|---|---|
| D-1 | {{REQUIRED: deliverable}} | {{REQUIRED: path or format}} | {{REQUIRED: observable properties}} | {{REQUIRED: explicit exclusions}} |
| D-DELIVERY | 可分发客户包 | `delivery_root` 指向的独立目录 | 客户 README、运行文件、所需文档与验证入口 | Agent 控制面、内部计划、真实凭据、数据库、缓存和日志 |

## 3. 范围

### 范围内

- {{REQUIRED: in-scope capability or work}}

### 范围外

- {{REQUIRED: non-goal}}

### 不可擅自改变

- 交付物 ID、验收条件、生产数据、对外行为和风险权限。

## 4. 验收合同

| 验收 ID | 对应交付物 | 可观察条件 | 验证方式 | 需要人工审批 |
|---|---|---|---|---|
| AC-1 | D-1 | {{REQUIRED: binary observable condition}} | {{REQUIRED: command, inspection, or review}} | NO |
| AC-DELIVERY | D-DELIVERY | 独立交付目录存在，产品在该目录验证通过且固定禁入项为零 | `_loop/DELIVERY.md` 中的构建、产品验证与泄漏扫描 | NO |

详细证据记录在 [`EVALUATION.md`](EVALUATION.md)。执行开始后不得为了让结果通过而降低本表标准；变更必须记录在 `_loop/decisions/` 并由项目所有者批准。

## 5. Loop 选择

- 模式：`GOAL`
- 选择理由：{{REQUIRED: why TURN, GOAL, TIME, or PROACTIVE fits}}
- 触发方式：{{REQUIRED: user request, event, or schedule}}
- 正常停止：所有验收项通过。
- 异常停止：风险闸门、真实阻塞或预算熔断。

合法模式：`TURN`、`GOAL`、`TIME`、`PROACTIVE`。默认使用 `GOAL`；只有任务幂等、验收确定、风险权限明确时才使用 `TIME` 或 `PROACTIVE`。

## 6. 权限

### 无需再次确认

- 在项目根目录内读取文件和运行只读诊断。
- 创建交付所需的新文件。
- 在合同已批准的 `delivery_root` 创建独立客户交付目录。
- 对明确在范围内的文件做可回滚修改。
- 运行本地测试、构建、lint 和静态检查。

### 必须暂停批准

- 删除、批量覆盖、不可逆迁移、生产环境变更、付费资源、外部发布或通信。
- {{REQUIRED: project-specific approval gates or NONE}}

## 7. 约束与偏好

- 平台/运行环境：{{REQUIRED: environment}}
- 必须复用：{{REQUIRED: existing assets or NONE}}
- 禁止引入：{{REQUIRED: dependencies, approaches, or NONE}}
- 质量要求：{{REQUIRED: performance, accessibility, security, writing, or other qualities}}

## 8. 已知事实与假设

| ID | 类型 | 内容 | 依据 | 若错误的影响 |
|---|---|---|---|---|
| A-1 | ASSUMPTION | {{REQUIRED: minimal reversible assumption}} | {{REQUIRED: source or inference}} | {{REQUIRED: impact}} |

重大假设使用 `_loop/decisions/` 中的决策记录；不记录私密思维链。

## 9. 预算

| 指标 | 硬上限 |
|---|---:|
| 项目总轮次 | 12 |
| 单任务尝试 | 3 |
| 同一错误连续出现 | 2 |
| 连续无进展轮次 | 2 |
| 主模型调用 | {{REQUIRED: integer or UNAVAILABLE}} |
| 墙钟时间 | {{REQUIRED: duration}} |

若平台提供精确 token 数据，在 `_loop/BUDGET.md` 额外记录；精确 token 不可见时使用以上代理指标。

## 10. 完成定义

只有在全部交付物存在、独立客户交付目录已经构建并在目录内验证、`AC-DELIVERY` 与其他验收 ID 均有最新 `PASS` 证据、没有未解决阻塞或失败验证、状态文件已更新且最终审计通过时，本项目才是 `COMPLETE`。源工作区本身不得冒充客户交付物。
