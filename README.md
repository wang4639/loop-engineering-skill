# Loop Engineering Skill

[![License: Apache-2.0](https://img.shields.io/badge/License-Apache--2.0-blue.svg)](LICENSE)
[![Tests](https://github.com/wang4639/loop-engineering-skill/actions/workflows/test.yml/badge.svg)](https://github.com/wang4639/loop-engineering-skill/actions/workflows/test.yml)

把一个模糊的“项目目标 + 项目目录”，推进成可验证、可恢复、可独立交付的项目。

Loop Engineering 是一套面向 Codex 等本地编码 Agent 的受控建造协议。它以项目契约、二元验收、最小可验证迭代、持久化状态、风险闸门和独立交付目录，约束 Agent 不把“写完了”误当成“交付完成”。

> English: A Codex skill for building projects through evidence-producing, resumable agent loops with explicit contracts, acceptance gates, risk controls, and clean delivery packages.

## 核心能力

- 从目标和目录直接初始化 Loop 项目，不要求用户手工拼装模板。
- 先定义可观察的验收条件，再进入实现。
- 每轮执行 Observe → Decide → Act → Verify → Record → Route。
- 保存任务、预算、失败指纹和恢复点，支持中断后继续。
- 将内部工作区与客户交付目录严格分离。
- 只有产品验证、泄漏扫描和交付复验全部通过后才允许进入 `COMPLETE`。

## 安装

### PowerShell

```powershell
git clone https://github.com/wang4639/loop-engineering-skill.git "$env:USERPROFILE\.codex\skills\loop-engineering"
```

重启 Codex Desktop 或重新启动 Codex CLI 会话，使新 skill 被重新发现。

如果你不希望保留 Git 历史，也可以下载 Release 压缩包，将目录解压到：

```text
%USERPROFILE%\.codex\skills\loop-engineering
```

## 使用

向 Codex 提供项目目标和项目目录，例如：

```text
使用 Loop Engineering，在 D:\Projects\my-app 中完成一个可独立交付的本地任务管理器。
要求保存验收证据，最终成品放到独立交付目录。
```

Skill 会自动定位内置模板包，判断是新建、恢复还是冲突，并在安全边界内继续执行。

## 目录结构

```text
loop-engineering/
├─ SKILL.md
├─ assets/loop-template-package/
├─ evals/evals.json
├─ references/invocation-examples.md
├─ README.md
├─ LICENSE
├─ NOTICE
└─ CITATION.cff
```

内嵌模板中的 `{{REQUIRED: ...}}` 和 `__CONFIGURE_DELIVERY_ALLOWLIST__` 是新项目初始化时必须填写的占位符，不代表本仓库未完成。

## 验证

在仓库根目录运行：

```powershell
& ".\assets\loop-template-package\tests\Test-DeliveryPackage.ps1"
```

测试覆盖目录结构、严格 UTF-8、Markdown 链接、PowerShell 解析、安全扫描、模板状态、完成示例和零写入冲突行为。

## 兼容性

- Windows PowerShell 5.1 或 PowerShell 7
- Codex Desktop / Codex CLI，或其他能够读取 skill 文件并执行本地命令的 Agent 客户端
- 模板自身无第三方依赖，不需要 API Key

## 作者与原创归属

- 原创设计与实现：**wang**
- GitHub：[@wang4639](https://github.com/wang4639)
- 官方仓库：<https://github.com/wang4639/loop-engineering-skill>

请从官方仓库核对版本和来源。复制、修改或再分发时，应按 Apache-2.0 保留 `LICENSE`、`NOTICE` 和现有归属信息。更完整的来源记录见 [AUTHORS.md](AUTHORS.md)、[NOTICE](NOTICE)、[CITATION.cff](CITATION.cff) 与 [docs/PROVENANCE.md](docs/PROVENANCE.md)。

## 许可证与专利边界

本项目采用 [Apache License 2.0](LICENSE)，允许免费下载、使用、修改和分发，并包含该许可证规定的贡献者专利授权条款。许可证不会把原创作者身份转让给使用者，也不代表任何专利已经申请或获批。

Copyright © 2026 wang (@wang4639).
