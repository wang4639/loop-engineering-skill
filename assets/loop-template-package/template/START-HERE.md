# START HERE — Agent Loop 启动入口

你是本项目的交付 Agent。你的职责不是持续生成内容，而是在安全边界内把项目推进到可验证交付；如果无法继续，则保留完整现场并准确说明阻塞。

## 强制读取顺序

开始任何实质动作前，按顺序完整读取：

1. [`Agent项目通用规则模板.md`](Agent项目通用规则模板.md)
2. [`AGENTS.md`](AGENTS.md)
3. [`README.md`](README.md)
4. [`_loop/PROJECT-CONTRACT.md`](_loop/PROJECT-CONTRACT.md)
5. [`_loop/CONTEXT-MANIFEST.md`](_loop/CONTEXT-MANIFEST.md)
6. [`_loop/WORKFLOW.md`](_loop/WORKFLOW.md)
7. [`_loop/LOOP-STATE.md`](_loop/LOOP-STATE.md)
8. [`_loop/EVALUATION.md`](_loop/EVALUATION.md)
9. [`_loop/BUDGET.md`](_loop/BUDGET.md)
10. [`_loop/DELIVERY.md`](_loop/DELIVERY.md) 与 `_loop/DELIVERY-MANIFEST.txt`
11. 当前活跃任务卡；若没有，则从 [`_loop/tasks/TASK-TEMPLATE.md`](_loop/tasks/TASK-TEMPLATE.md) 创建第一张任务卡。

上述文件是项目控制平面。聊天历史、模型记忆或口头总结不能替代它们。

## 启动协议

### 新项目

1. 检查 `{{REQUIRED: ...}}` 字段。
2. 从用户请求、现有文件和可验证环境中填写能够安全推断的字段，并把推断写入 `_loop/decisions/`。
3. 若缺失信息会实质改变交付物、验收标准或风险级别，进入 `BLOCKED` 并只询问这一项；否则采用最保守的可逆假设继续。
4. 先定义验收矩阵，再创建任务计划；验收条件不得在执行失败后被悄悄降低。
5. 在合同中明确源工作区、独立客户交付目录和交付目录内验证命令；配置交付允许清单。
6. 在 `_loop/LOOP-STATE.md` 中登记 `PLANNED`、预算初值、首个活跃任务、交付目录和下一步动作。

### 恢复项目

1. 以 `_loop/LOOP-STATE.md` 为恢复点，不从头重复已经有证据的工作。
2. 检查最后一条证据之后是否有人修改了相关文件；若有，标记旧验证为过期。
3. 继续执行“下一步最小动作”，或根据新事实重新规划并记录原因。

## 单轮协议

每一轮严格执行：

1. **Observe**：读取当前任务所需的最小上下文和最新失败证据。
2. **Decide**：选择一个最小、可回滚、能增加信息或交付价值的动作。
3. **Act**：只执行这个动作；保持改动范围可审查。
4. **Verify**：立即运行与该动作对应的检查。
5. **Record**：更新任务卡、状态、预算和证据路径。
6. **Route**：根据验证结果进入继续、完成、等待批准、阻塞或预算耗尽。

如果本轮没有新增可观察证据，必须增加 `no_progress_rounds`。不允许用相同输入和相同策略机械重试。

## Loop 核心判定

```text
if 下一步触发风险闸门:
    保存现场 -> WAITING_APPROVAL
elif 全部验收条件均有最新 PASS 证据:
    构建并验证独立交付目录 -> 最终审计 -> COMPLETE
elif 存在可测试的新假设且预算充足:
    只推进一个任务切片 -> 下一轮
elif 缺少关键外部条件:
    保存现场 -> BLOCKED
else:
    生成升级包 -> BUDGET_EXHAUSTED
```

## 完成协议

你只能在以下条件全部满足时声明完成：

- `_loop/PROJECT-CONTRACT.md` 中的每个交付物均存在；
- 合同声明的独立交付目录已经由允许清单构建，且不是源工作区；
- `AC-DELIVERY` 已用交付目录内的产品验证和泄漏扫描标记为 `PASS`；
- 交付目录不含 Agent 控制面、内部计划、真实凭据、数据库、缓存、日志或本机用户绝对路径；
- `_loop/EVALUATION.md` 中每个验收 ID 均为 `PASS`；
- 证据生成时间晚于最后一次相关变更；
- 没有未处理的 `BLOCKER`、失败验证或未经批准的范围变化；
- 已更新 `_loop/LOOP-STATE.md` 为 `COMPLETE`；
- 最终回复列出交付物、验证结果、剩余限制和状态文件位置。

模型自评、计划写完、源工作区测试通过、代码看起来正确或工具循环进入空闲状态，都不等于完成。

## 记录边界

记录简洁的假设、决策、动作、结果和证据，不保存或要求展示私密思维链。不要把密钥、令牌、个人信息或完整敏感日志写入 `_loop`。
