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

> 请在系统终端中运行下面的命令，不要把 PowerShell 命令直接发到 Codex 或 Claude Code 的聊天输入框。Windows 请打开 PowerShell；macOS/Linux 请打开 Bash、Zsh 等终端。

### Codex

根据 [Codex 官方文档](https://learn.chatgpt.com/docs/build-skills#where-to-save-skills)，当前个人级 Skills 目录是 `~/.agents/skills`，项目级目录是项目中的 `.agents/skills`。

#### 快速安装

Windows PowerShell：

```powershell
git clone https://github.com/wang4639/loop-engineering-skill.git "$env:USERPROFILE\.agents\skills\loop-engineering"
```

macOS/Linux：

```bash
git clone https://github.com/wang4639/loop-engineering-skill.git "$HOME/.agents/skills/loop-engineering"
```

首次安装优先使用上面的单行命令。如果安装失败、目标目录已经存在，或需要更新现有 Skill，请使用下面的可靠方案。

#### 可靠安装或更新

Windows PowerShell：

```powershell
$repo = "https://github.com/wang4639/loop-engineering-skill.git"
$skillsRoot = Join-Path $env:USERPROFILE ".agents\skills"
$skillDir = Join-Path $skillsRoot "loop-engineering"
New-Item -ItemType Directory -Force -Path $skillsRoot | Out-Null

if (Test-Path -LiteralPath (Join-Path $skillDir ".git")) {
    git -C $skillDir pull --ff-only
} elseif (Test-Path -LiteralPath $skillDir) {
    throw "目标目录已存在但不是 Git 仓库：$skillDir"
} else {
    git clone $repo $skillDir
}

if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath (Join-Path $skillDir "SKILL.md") -PathType Leaf)) {
    throw "安装失败：没有在 $skillDir 找到有效的 SKILL.md"
}
"安装成功：$skillDir"
```

macOS/Linux：

```bash
(
  set -e
  repo="https://github.com/wang4639/loop-engineering-skill.git"
  skills_root="$HOME/.agents/skills"
  skill_dir="$skills_root/loop-engineering"
  mkdir -p "$skills_root"

  if [ -d "$skill_dir/.git" ]; then
    git -C "$skill_dir" pull --ff-only
  elif [ -e "$skill_dir" ]; then
    echo "目标目录已存在但不是 Git 仓库：$skill_dir" >&2
    false
  else
    git clone "$repo" "$skill_dir"
  fi

  test -f "$skill_dir/SKILL.md"
  echo "安装成功：$skill_dir"
)
```

只想让某个 Codex 项目使用时，把上面 Windows 命令的 `$skillsRoot` 改为：

```powershell
$skillsRoot = Join-Path (Get-Location) ".agents\skills"
```

安装后在 Codex 中运行 `/skills` 或输入 `$` 查找 `loop-engineering`。Codex 通常会自动发现新增 Skill；若未出现，请重启 Codex Desktop、CLI 或 IDE 会话。

### Claude Code

Claude Code 支持个人级和项目级 Skills，其 [官方目录](https://code.claude.com/docs/en/slash-commands#where-skills-live) 分别是 `~/.claude/skills` 和项目中的 `.claude/skills`。

#### 快速安装

Windows PowerShell：

```powershell
git clone https://github.com/wang4639/loop-engineering-skill.git "$env:USERPROFILE\.claude\skills\loop-engineering"
```

macOS/Linux：

```bash
git clone https://github.com/wang4639/loop-engineering-skill.git "$HOME/.claude/skills/loop-engineering"
```

首次安装优先使用上面的单行命令。如果安装失败、目标目录已经存在，或需要更新现有 Skill，请使用下面的可靠方案。

#### 可靠安装或更新

Windows PowerShell：

```powershell
$repo = "https://github.com/wang4639/loop-engineering-skill.git"
$skillsRoot = Join-Path $env:USERPROFILE ".claude\skills"
$skillDir = Join-Path $skillsRoot "loop-engineering"
New-Item -ItemType Directory -Force -Path $skillsRoot | Out-Null

if (Test-Path -LiteralPath (Join-Path $skillDir ".git")) {
    git -C $skillDir pull --ff-only
} elseif (Test-Path -LiteralPath $skillDir) {
    throw "目标目录已存在但不是 Git 仓库：$skillDir"
} else {
    git clone $repo $skillDir
}

if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath (Join-Path $skillDir "SKILL.md") -PathType Leaf)) {
    throw "安装失败：没有在 $skillDir 找到有效的 SKILL.md"
}
"安装成功：$skillDir"
```

macOS/Linux：

```bash
(
  set -e
  repo="https://github.com/wang4639/loop-engineering-skill.git"
  skills_root="$HOME/.claude/skills"
  skill_dir="$skills_root/loop-engineering"
  mkdir -p "$skills_root"

  if [ -d "$skill_dir/.git" ]; then
    git -C "$skill_dir" pull --ff-only
  elif [ -e "$skill_dir" ]; then
    echo "目标目录已存在但不是 Git 仓库：$skill_dir" >&2
    false
  else
    git clone "$repo" "$skill_dir"
  fi

  test -f "$skill_dir/SKILL.md"
  echo "安装成功：$skill_dir"
)
```

只想让某个项目使用时，先进入项目根目录，再把上面 Windows 命令的 `$skillsRoot` 改为：

```powershell
$skillsRoot = Join-Path (Get-Location) ".claude\skills"
```

macOS/Linux 则把 `skills_root` 改为：

```bash
skills_root=".claude/skills"
```

安装后可在 Claude Code 中询问 `What skills are available?`，或输入 `/loop-engineering` 验证。Claude Code 会监控现有 Skills 目录；如果会话启动时顶层 `skills` 目录还不存在，请重启一次 Claude Code。

### 其他 Agent：通用安装

对于遵循 [Agent Skills 开放格式](https://agentskills.io/specification)的客户端，把完整仓库克隆到该客户端文档规定的个人级或项目级 Skills 根目录：

```text
<skills-root>/loop-engineering/SKILL.md
```

Agent Skills 规范定义的是目录格式，不统一规定每个客户端的自动发现路径。先从客户端文档查到真实路径，再替换下面的示例值；不要把字面量 `<skills-root>` 复制到命令中。

#### 快速安装模板

Windows PowerShell：

```powershell
git clone https://github.com/wang4639/loop-engineering-skill.git (Join-Path (Read-Host "请输入 Skills 根目录") "loop-engineering")
```

macOS/Linux：

```bash
read -rp "请输入 Skills 根目录: " skills_root && git clone https://github.com/wang4639/loop-engineering-skill.git "$skills_root/loop-engineering"
```

如果单行命令安装失败、目标目录已经存在，或需要更新，请使用下面带检查的可靠方案。

#### 可靠安装或更新模板

Windows PowerShell：

```powershell
$repo = "https://github.com/wang4639/loop-engineering-skill.git"
$skillsRoot = Read-Host "请输入客户端文档规定的 Skills 根目录"
if ([string]::IsNullOrWhiteSpace($skillsRoot)) {
    throw "Skills 根目录不能为空"
}
$skillDir = Join-Path $skillsRoot "loop-engineering"
New-Item -ItemType Directory -Force -Path $skillsRoot | Out-Null

if (Test-Path -LiteralPath (Join-Path $skillDir ".git")) {
    git -C $skillDir pull --ff-only
} elseif (Test-Path -LiteralPath $skillDir) {
    throw "目标目录已存在但不是 Git 仓库：$skillDir"
} else {
    git clone $repo $skillDir
}

if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath (Join-Path $skillDir "SKILL.md") -PathType Leaf)) {
    throw "安装失败：没有在 $skillDir 找到有效的 SKILL.md"
}
"安装成功：$skillDir"
```

macOS/Linux：

```bash
(
  set -e
  repo="https://github.com/wang4639/loop-engineering-skill.git"
  printf "请输入客户端文档规定的 Skills 根目录: "
  read -r skills_root
  test -n "$skills_root"
  skill_dir="$skills_root/loop-engineering"
  mkdir -p "$skills_root"

  if [ -d "$skill_dir/.git" ]; then
    git -C "$skill_dir" pull --ff-only
  elif [ -e "$skill_dir" ]; then
    echo "目标目录已存在但不是 Git 仓库：$skill_dir" >&2
    false
  else
    git clone "$repo" "$skill_dir"
  fi

  test -f "$skill_dir/SKILL.md"
  echo "安装成功：$skill_dir"
)
```

如果客户端明确采用 `.agents/skills`，可直接复用上面的 Codex 安装命令。不同客户端的发现、重载和调用方式可能不同，请以客户端文档为准。对于尚不支持自动发现的 Agent，可在会话中直接提供 `SKILL.md` 的绝对路径，并要求它完整读取后按其中协议执行。

### Release 压缩包安装

如果不希望保留 Git 历史，可以下载 [最新 Release](https://github.com/wang4639/loop-engineering-skill/releases/latest) 压缩包。解压后把目录重命名为 `loop-engineering`，再放到对应客户端的 Skills 根目录；最终必须让 `SKILL.md` 直接位于下面这个位置，不能多套一层压缩包目录。例如 Codex 的个人级目录是：

```text
%USERPROFILE%\.agents\skills\loop-engineering
```

脚本运行需要 Windows PowerShell 5.1 或 PowerShell 7。macOS/Linux 用户应确保能够通过 `pwsh` 运行 PowerShell 7。

### 安装故障排查

- `destination path ... already exists`：不要再次执行裸 `git clone`。运行上面的可重复安装命令，它会对已有 Git 仓库执行 `git pull --ff-only`；若目录不是 Git 仓库，请先人工检查其中内容，避免误覆盖。
- `git` 不是命令或 `command not found`：先安装 Git，并在新终端中确认 `git --version` 能运行。
- `Could not resolve host`、连接超时或 TLS 错误：这是本机网络、代理、防火墙或 GitHub 可达性问题，不是目标目录问题。可运行 `git ls-remote https://github.com/wang4639/loop-engineering-skill.git HEAD` 单独测试仓库连通性。
- 命令看似成功但 Agent 找不到 Skill：确认目标位置存在 `loop-engineering/SKILL.md`，并按对应客户端说明重启或刷新 Skills 列表。
- Windows 的 `$env:USERPROFILE`、`Join-Path` 只适用于 PowerShell；CMD、Git Bash、WSL、macOS 和 Linux 请使用各自对应的命令块。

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
