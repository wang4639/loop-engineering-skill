---
contract_version: 1
contract_status: COMPLETE
project_id: "cold-start-demo"
loop_mode: GOAL
owner: "template maintainer"
source_workspace: "."
delivery_root: "交付版"
delivery_verify_command: "PowerShell exact file and heading checks from the delivery root"
---

# Project Contract

## 1. 项目身份

- 项目名称：Cold Start Demo
- 一句话目标：创建一个具备规定结构并有确定性验证证据的 Markdown 交付物。
- 用户/受众：第一次采用本模板的人和 Agent。
- 当前阶段：greenfield delivery。

## 2. 交付物

| ID | 交付物 | 位置/形式 | 必须具备 | 不包含 |
|---|---|---|---|---|
| D-1 | 示例交付文档 | `交付版/DELIVERABLE.md` | 标题、Outcome 与 Verification 三个规定标题 | 外部服务、部署或破坏性操作 |
| D-DELIVERY | 可分发示例包 | `交付版/` | 客户 README 与示例交付文档 | Agent 控制面、内部计划、凭据和生成物 |

## 3. 范围

### 范围内

- 创建并验证一个最小 Markdown 交付物。
- 保存任务、决策、证据和最终状态。
- 按允许清单构建独立干净交付目录。

### 范围外

- 调用外部服务、发布内容、删除或覆盖用户文件。

### 不可擅自改变

- D-1、D-DELIVERY、AC-1、AC-2、AC-DELIVERY 及全局风险闸门。

## 4. 验收合同

| 验收 ID | 对应交付物 | 可观察条件 | 验证方式 | 需要人工审批 |
|---|---|---|---|---|
| AC-1 | D-1 | `交付版/DELIVERABLE.md` 是普通文件 | PowerShell `Test-Path -PathType Leaf` | NO |
| AC-2 | D-1 | 交付版内三个规定标题均为独立精确行 | PowerShell 逐项精确匹配 | NO |
| AC-DELIVERY | D-DELIVERY | 独立交付目录存在、只含允许文件且固定禁入项为零 | 构建器哈希检查与模板验证器 | NO |

详细证据记录在 [`EVALUATION.md`](EVALUATION.md)。

## 5. Loop 选择

- 模式：`GOAL`
- 选择理由：目标单一、风险低，且两个验收项都可确定性自动检查。
- 触发方式：模板包冷启动演练。
- 正常停止：AC-1 和 AC-2 均通过最终审计。
- 异常停止：风险闸门、真实阻塞或预算熔断。

## 6. 权限

### 无需再次确认

- 在示例目录内创建交付物和 `_loop` 记录。
- 运行本地只读验证。

### 必须暂停批准

- 删除、覆盖、外部发布、系统修改或范围扩张。
- 项目特定额外闸门：NONE。

## 7. 约束与偏好

- 平台/运行环境：Windows PowerShell 与 UTF-8 Markdown。
- 必须复用：模板提供的控制文件。
- 禁止引入：外部依赖。
- 质量要求：证据可复查，状态彼此一致。

## 8. 已知事实与假设

| ID | 类型 | 内容 | 依据 | 若错误的影响 |
|---|---|---|---|---|
| A-1 | FACT | PowerShell 可以确定性检查文件和标题 | 本地命令输出 | 验收需要改用其他本地工具 |

重大选择记录在 [`decisions/DEC-001-loop-mode.md`](decisions/DEC-001-loop-mode.md)。

## 9. 预算

| 指标 | 硬上限 |
|---|---:|
| 项目总轮次 | 3 |
| 单任务尝试 | 2 |
| 同一错误连续出现 | 2 |
| 连续无进展轮次 | 1 |
| 主模型调用 | UNAVAILABLE |
| 墙钟时间 | 15 minutes |

## 10. 完成定义

D-1 和独立交付目录存在，AC-1、AC-2 与 AC-DELIVERY 均有最后一次相关变更之后生成的 PASS 证据，最终审计全部勾选，控制文件状态一致。
