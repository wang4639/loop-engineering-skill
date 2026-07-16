---
name: loop-engineering
description: "Use this skill whenever the user wants to create, complete, or resume a project with Loop Engineering or a controlled Agent Loop as the internal construction protocol—especially when they mention Loop Engineering, loop 模板/模版, 项目契约, 自主完成项目, 证据化验收, or an independent 交付版. It bootstraps the bundled template, drives evidence-producing iterations, and produces a clean verified delivery directory. Do not use for ordinary for/while loops, one-off edits, or analysis-only work that does not ask to build or resume a project."
compatibility: "Windows PowerShell 5.1 or PowerShell 7; local filesystem read/write and command execution."
---

# Loop Engineering

把用户给出的“项目目标 + 项目目录”直接推进成可验证、可恢复、可交付的项目。Loop 是内部建造协议，不是最终产品的运行依赖。不要只返回计划、教程或初始化命令；在权限和安全边界内实际执行，直到验收通过或出现真实停止条件。

## 1. 确认最小输入

从当前请求、工作区和现有文件中提取：

- 项目目标：做什么、给谁用、解决什么问题；
- 项目根目录；
- 用户明确要求的交付物、约束和完成标准；
- 可复用的输入材料或现有实现。

如果目标与目录都明确，直接开始。若目录未写出，但当前工作目录显然就是用户指向的项目根目录，可使用当前目录并在进度中说明。只有无法安全确定写入位置，或缺失信息会实质改变交付物、验收标准或风险级别时，才询问一个最小问题。

## 2. 定位内置模板

将本 `SKILL.md` 所在目录记为 `skillRoot`，从相对位置加载模板包：

```text
assets/loop-template-package/
```

不要依赖模板包最初的桌面路径，也不要要求用户再次粘贴模板路径或那段固定启动语。模板版本和操作说明以资产内的 `VERSION.txt`、`README.md` 与 `使用说明.md` 为准。

PowerShell 中按以下方式构造路径；把占位内容替换成当前实际加载的 `SKILL.md` 绝对路径：

```powershell
$skillRoot = Split-Path -Parent "<absolute path to this SKILL.md>"
$packageRoot = Join-Path $skillRoot "assets\loop-template-package"
$initializer = Join-Path $packageRoot "scripts\Initialize-LoopProject.ps1"
$validator = Join-Path $packageRoot "scripts\Validate-LoopTemplate.ps1"
```

## 3. 判断启动、恢复或冲突

先解析项目根目录的绝对路径，读取对该目录生效的用户规则与项目级 `AGENTS.md`，再按下列分支处理：

### 已初始化项目

如果项目已有 `START-HERE.md`、`_loop/LOOP-STATE.md` 和 `_loop/PROJECT-CONTRACT.md`，不要重复初始化。完整读取 `START-HERE.md` 规定的控制平面，从持久化状态和最新证据恢复；不要从聊天记忆猜进度，也不要重做仍然新鲜的通过项。

### 新项目或无同名控制文件的目录

先预检，再实际初始化：

```powershell
& $initializer -Destination $projectRoot -WhatIf
& $initializer -Destination $projectRoot
```

初始化器会在写入前检查全部同名路径；目标目录可以包含无冲突的输入材料，它不会覆盖或删除这些文件。初始化成功后，立即从新项目的 `START-HERE.md` 进入启动协议。

### 部分模板或同名文件冲突

不要覆盖、删除或偷偷拼接。保存初始化器给出的完整冲突清单，检查目标是否其实是一个应当恢复的 Loop 项目。若不是，说明已确认的零写入结果，并请用户只决定如何处理这些会改变项目语义的同名文件。

## 4. 先建立可执行契约

按 `START-HERE.md` 的顺序完整读取控制平面，然后在实质开发前完成：

1. 根据用户目标填写 `_loop/PROJECT-CONTRACT.md`，明确交付物、范围、非目标、权限、质量约束和独立交付目录；
2. 先定义二元、可观察、尽量确定性的验收条件，再建立 `_loop/EVALUATION.md`；
3. 为客户交付固定保留 `AC-DELIVERY`，不得用源工作区测试代替；
4. 把可逆假设和重要取舍写入 `_loop/decisions/`，但不保存私密思维链；
5. 创建第一张任务卡，并把 `_loop/LOOP-STATE.md` 更新到 `PLANNED`；
6. 为预算和熔断字段填入当前平台可观察的值；不可观察时使用 `UNAVAILABLE`，不要伪造数字。

`delivery_root` 默认使用项目根目录下独立的 `交付版/`，除非用户指定别处。验收命令必须能够从该交付目录执行，并拥有明确成功签名。

## 5. 选择 Loop 模式

| 模式 | 适用情形 | 正常停止 |
|---|---|---|
| `GOAL` | 有明确有限交付物的新项目；默认选择 | 全部验收项通过 |
| `TURN` | 用户明确要求逐轮评审或一次只推进一小步 | 本轮承诺完成并保存状态 |
| `TIME` | 用户给出明确时间盒，且动作幂等、验收确定 | 时间盒结束或验收通过 |
| `PROACTIVE` | 持续监控或事件驱动工作，且权限、预算、停止条件已明确 | 事件目标满足或停止条件触发 |

不要因为任务复杂就默认多 Agent、RAG、数据库或外部服务；只在项目目标确实需要且收益大于成本时引入。

## 6. 自主执行受控 Loop

每轮只推进一个可验证切片：

1. **Observe**：读取当前任务所需的最小上下文和最新失败证据；
2. **Decide**：选择一个最小、可回滚、能增加信息或交付价值的动作；
3. **Act**：执行范围内动作，保留用户已有修改，不顺手扩张范围；
4. **Verify**：立即运行最窄相关检查，再按风险逐步扩大验证；
5. **Record**：更新任务卡、状态、预算、错误指纹和证据路径；
6. **Route**：继续、进入交付验证，或按真实原因停止。

对不改变交付语义的缺失信息，采用保守、可逆的合理假设并记录。重试前必须改变假设、输入、工具或策略；同一错误或无进展达到模板熔断阈值后停止机械重试。

在仍有安全、范围内、能产生新证据的动作时继续工作，不要仅因写完代码、生成文件、计划完成或工具暂时空闲就结束。

## 7. 构建并复验独立交付版

产品在源工作区达到候选状态后：

1. 运行源工作区的产品测试、构建、静态检查和适用的质量验证；
2. 配置 `_loop/DELIVERY-MANIFEST.txt` 为明确白名单，移除占位标记；
3. 用项目内的 `scripts/Build-DeliveryPackage.ps1` 构建独立 `交付版/`；
4. 从交付版目录重新运行契约中的产品验证，不能复用源工作区的通过结论；
5. 对交付版执行控制文件、真实凭据、本机路径、数据库、日志、缓存和白名单外文件扫描；
6. 把命令、退出状态、关键输出和时间写入 `_loop/evidence/`；
7. 运行内置结构验证：

```powershell
& $validator -ProjectRoot $projectRoot
```

只有产品验收、泄漏扫描、`AC-DELIVERY`、证据新鲜度和结构验证全部通过，才能把合同、评估与 Loop 状态一致地更新为 `COMPLETE`。任何一项失败都要保留真实状态和失败证据。

## 8. 风险闸门与停止条件

先完成所有不依赖风险动作的安全工作。以下情况暂停并留下可恢复现场：

- `WAITING_APPROVAL`：删除、批量覆盖、不可逆迁移、生产变更、付费资源、外部发布或通信等需要明确授权；
- `BLOCKED`：缺少会改变交付语义的需求、凭据、权限或外部服务；
- `BUDGET_EXHAUSTED`：达到硬预算、同错重复或连续无新证据。

停止时更新 `_loop/LOOP-STATE.md`，写清最后成功证据、未通过验收项、失败指纹、已排除假设、恢复所需的一个最小输入，以及恢复后的下一步最小动作。

始终服从当前用户指令、全局规则和更具体的项目规则。模板是工作协议，不会扩大文件、外部系统或高风险操作的授权。

## 9. 最终报告

最终回复优先给结果，并包含：

- 客户交付版的完整路径；
- 项目实际实现了什么；
- 产品测试与从交付版复验的结果；
- 安全与内部信息泄漏扫描结果；
- Loop 最终状态；
- 仍然存在的真实限制或阻塞；
- 源工作区内状态与关键证据文件的位置。

如果不是 `COMPLETE`，不要使用“已完成”“全部通过”等措辞；准确报告当前状态和继续所需条件。

## 资源

- `assets/loop-template-package/`：完整、可移植的 Loop 模板包快照；
- `references/invocation-examples.md`：常见调用方式和不应触发的近似场景；
- `evals/evals.json`：用于回归检查新建、恢复和冲突处理的代表性测试提示。

## 项目来源

- 原创作者：wang（GitHub：[@wang4639](https://github.com/wang4639)）
- 官方仓库：<https://github.com/wang4639/loop-engineering-skill>
- 许可证：Apache License 2.0；复制或再分发时请保留仓库中的 `LICENSE` 与 `NOTICE`。
