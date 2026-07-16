# Architecture

## 1. 目标

该模板把任意新项目转换成可恢复、可验证、有预算和有风险边界的 Agent 交付流程。它不实现具体业务 Agent，而是规定 Agent 如何理解项目、装配上下文、执行任务、保存状态和证明完成。

## 2. 四层职责

| 层 | 文件/组件 | 职责 |
|---|---|---|
| Prompt | `START-HERE.md`、`AGENTS.md`、任务卡 | 单轮角色、输入、输出和禁止行为 |
| Context | `_loop/CONTEXT-MANIFEST.md`、`LOOP-STATE.md` | 每轮最小必要上下文与可恢复摘要 |
| Harness | 初始化/验证脚本、任务/证据/决策目录 | 权限、工具边界、持久化和结构检查 |
| Loop | `_loop/WORKFLOW.md`、`BUDGET.md`、`EVALUATION.md` | 继续、验证、重试、完成、熔断和升级 |
| Delivery | `_loop/DELIVERY.md`、交付白名单、构建脚本 | 将内部源工作区收敛为可直接交付的干净产品目录 |

## 3. 数据流

```text
用户目标
  → 项目契约
  → Context 装配
  → 单一活跃任务
  → 最小动作
  → 外部验证
  → 状态与证据
  → 白名单构建独立交付版
  → 从交付版重跑产品验证与泄漏扫描
  → 完成 / 继续 / 等待批准 / 阻塞 / 预算耗尽
```

## 4. 与通用 Agent 规则的映射

- `core` 概念由 WORKFLOW、LOOP-STATE 和 BUDGET 承担。
- `prompts` 概念由 START-HERE、AGENTS 和任务卡承担。
- `skills` 概念由任务方法、验收方法和决策记录承担；具体项目可按需增加代码 Skill。
- `integrations` 只有本地文件脚本；模型、Web、数据库等连接由具体项目按需实现。
- `config` 由 PROJECT-CONTRACT 和 CONTEXT-MANIFEST 承担。
- `tests/evals` 由验证脚本、EVALUATION 和 evidence 共同承担。

没有创建 `src/`、数据库、RAG、多 Agent 或浏览器目录，因为交付物是项目架构模板而不是某一业务 Agent；通用规则明确要求可选能力按需启用。

## 5. 状态与完成

合法主路径为：

```text
INTAKE → PLANNED → EXECUTING → VERIFYING → COMPLETE
```

旁路状态包括 `WAITING_APPROVAL`、`BLOCKED` 和 `BUDGET_EXHAUSTED`。Agent 空闲、代码写完或模型自评通过都不等于 `COMPLETE`。

源工作区与客户交付目录是两个不同的信任边界：前者保存可恢复的建造过程，后者只保存客户需要的产品文件。`COMPLETE` 必须同时满足业务验收和 `AC-DELIVERY`，不能把整个源工作区当作客户成品。

## 6. 安全边界

- 初始化冲突时零写入。
- 交付构建执行完整预检、显式白名单和冲突零写入，不覆盖既有交付目录。
- 不包含删除或外部副作用能力。
- 新项目的风险动作由 AGENTS 和项目契约共同约束。
- 密钥不进入模板；外部连接必须由具体项目安全注入。
