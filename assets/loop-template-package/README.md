# Project Loop Template — 客户交付版

版本：1.1.0

这是一套模型无关、框架无关的新项目 Agent Loop 模板。它把 Prompt、Context、Harness 和 Loop 四层职责拆开，通过项目契约、最小上下文、可恢复状态、外部验收证据、预算熔断和风险审批，让 AI 在明确边界内自主推进项目。

Loop 是项目的**内部建造协议**，不是最终产品的运行依赖。初始化后的项目根目录是源工作区；AI 必须把可直接交付、出售或上传的成品构建到独立的 `交付版/`，客户目录不得包含 `_loop`、Agent 规则、任务卡、证据、内部计划或本机运行数据。

本产品不承诺抽象意义上的“绝对完美”。它提供的是可审计的交付机制：只有全部约定交付物存在、全部验收条件拥有最后一次相关变更之后生成的通过证据，项目才能标记为完成。

## 快速开始

### 1. 初始化新项目

在本目录打开 PowerShell：

```powershell
& ".\scripts\Initialize-LoopProject.ps1" -Destination "D:\Projects\MyAgentProject"
```

初始化脚本在写入前检查全部同名路径。发现冲突时零写入；它不覆盖、不删除文件。

### 2. 启动 AI

把下面这段话交给 AI：

> 阅读项目根目录的 `START-HERE.md`，按启动协议建立项目契约并进入受控 loop，自主完成所有安全且范围内的工作；只有触发风险闸门或真实阻塞时才暂停。

### 3. 获取客户成品

AI 完成任务后，直接使用新项目中的 `交付版/`。如需手动重新构建，在新项目根目录运行：

```powershell
& ".\scripts\Build-DeliveryPackage.ps1"
```

构建内容只来自 `_loop/DELIVERY-MANIFEST.txt` 白名单。目标目录必须不存在或为空，脚本不会覆盖或删除已有文件。

### 4. 验证项目状态

```powershell
& ".\scripts\Validate-LoopTemplate.ps1" -ProjectRoot "D:\Projects\MyAgentProject"
```

## 运行要求

- Windows PowerShell 5.1 或 PowerShell 7；
- 无第三方依赖；
- 初始化和验证不调用模型、网络或外部服务；
- 模板本身不需要 API Key。

## 交付结构

```text
loop模版包交付版/
├─ README.md
├─ 使用说明.md
├─ Agent项目通用规则模板.md
├─ AGENTS.md
├─ SECURITY.md
├─ VERSION.txt
├─ .gitignore
├─ .env.example
├─ template/                  # 将被复制到新项目
├─ scripts/                   # 初始化与验证
├─ tests/                     # 交付包自检
├─ docs/                      # 架构与客户验收说明
└─ examples/cold-start-demo/  # 已完成的证据化示例
```

## 设计边界

- 默认单 Agent、`GOAL` 模式；不默认增加多 Agent、RAG、数据库或浏览器。
- `_loop/WORKFLOW.md` 承担编排与停止条件。
- `START-HERE.md`、`AGENTS.md` 和任务卡承担 Prompt/行为协议。
- `_loop/CONTEXT-MANIFEST.md` 控制每轮上下文。
- `_loop/EVALUATION.md` 和 `evidence/` 控制验收。
- `_loop/DELIVERY.md` 与 `_loop/DELIVERY-MANIFEST.txt` 定义源工作区和客户成品的边界。
- `scripts/Build-DeliveryPackage.ps1` 先扫描再按白名单复制，拒绝秘密、本机路径和内部控制面。
- PowerShell 脚本是受控文件系统集成，不连接模型供应商。

详细设计参见 [`docs/architecture.md`](docs/architecture.md)，完整操作参见 [`使用说明.md`](使用说明.md)，客户验收参见 [`docs/customer-acceptance.md`](docs/customer-acceptance.md)。

## 安全

模板不包含真实密钥、Cookie、私钥、数据库密码或生产连接串。需要外部模型或服务的具体项目应使用环境变量或密钥管理服务，详见 [`SECURITY.md`](SECURITY.md)。

## 许可说明

本交付包未附加通用开源许可证。复制、再发布和商业使用范围以交付双方的合同或书面授权为准。
