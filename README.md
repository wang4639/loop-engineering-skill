# Loop Engineering Skill

[![License: Apache-2.0](https://img.shields.io/badge/License-Apache--2.0-blue.svg)](LICENSE)
[![Tests](https://github.com/wang4639/loop-engineering-skill/actions/workflows/test.yml/badge.svg)](https://github.com/wang4639/loop-engineering-skill/actions/workflows/test.yml)

![Loop Engineering cover](assets/loop-engineering-cover.jpg)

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

本仓库是一个完整的 [Agent Skills](https://agentskills.io/) 目录。安装时请保留整个仓库，不要只复制 `SKILL.md`；内置模板、验证脚本和参考资料都由相对路径加载。

### Codex

个人级安装后，可在所有 Codex 项目中使用：

```powershell
git clone https://github.com/wang4639/loop-engineering-skill.git "$env:USERPROFILE\.codex\skills\loop-engineering"
```

重启 Codex Desktop 或重新启动 Codex CLI 会话，使新 skill 被重新发现。

### Claude Code

Claude Code 支持个人级和项目级 Skills。个人级安装适用于本机所有项目：

```powershell
git clone https://github.com/wang4639/loop-engineering-skill.git "$env:USERPROFILE\.claude\skills\loop-engineering"
```

只想让某个项目使用时，在该项目根目录运行：

```powershell
git clone https://github.com/wang4639/loop-engineering-skill.git ".claude\skills\loop-engineering"
```

在 macOS 或 Linux 上，将个人级目标路径写成：

```bash
git clone https://github.com/wang4639/loop-engineering-skill.git "$HOME/.claude/skills/loop-engineering"
```

Claude Code 通常会自动发现新增 Skill；如果会话启动时还不存在顶层 `skills` 目录，请重新启动一次 Claude Code。之后既可以让 Claude 根据任务自动调用，也可以输入 `/loop-engineering` 明确调用。

### 其他 Agent：通用安装

对于遵循 Agent Skills 开放格式的客户端，把完整仓库克隆到该客户端文档规定的个人级或项目级 Skills 根目录：

```text
<skills-root>/loop-engineering/SKILL.md
```

通用命令模板：

```powershell
git clone https://github.com/wang4639/loop-engineering-skill.git "<skills-root>\loop-engineering"
```

如果客户端采用跨 Agent 的 `.agents/skills` 目录，可在项目根目录安装：

```powershell
git clone https://github.com/wang4639/loop-engineering-skill.git ".agents\skills\loop-engineering"
```

不同客户端的自动发现目录可能不同，请以客户端文档为准。只要客户端能够读取完整目录、加载 `SKILL.md`，并允许 Agent 执行本地 PowerShell 命令，就可以使用本 Skill。对于尚不支持自动发现的 Agent，可在会话中直接提供 `SKILL.md` 的绝对路径，并要求它完整读取后按其中协议执行。

### Release 压缩包安装

如果不希望保留 Git 历史，可以下载 [最新 Release](https://github.com/wang4639/loop-engineering-skill/releases/latest) 压缩包，将解压后的完整目录放到对应客户端的 Skills 根目录。例如 Codex 的个人级目录是：

```text
%USERPROFILE%\.codex\skills\loop-engineering
```

脚本运行需要 Windows PowerShell 5.1 或 PowerShell 7。macOS/Linux 用户应确保能够通过 `pwsh` 运行 PowerShell 7。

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
