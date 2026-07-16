# Customer Delivery Package Rules

处理本目录前，先完整阅读 [`Agent项目通用规则模板.md`](Agent项目通用规则模板.md)。

## 范围

- 本目录是客户交付包，不是开发过程目录。
- 仅维护客户说明、可复制模板、脚本、测试、架构文档和完成示例。
- 不加入内部计划、私有路径、聊天记录、缓存、日志、密钥或供应商凭据。

## 修改原则

- 保持客户命令使用相对包路径，不依赖创建者的用户名或机器目录。
- 修改 `template/` 后同步评估 `examples/cold-start-demo/`、初始化脚本、验证脚本和测试。
- 任何完成声明必须来自 `tests/Test-DeliveryPackage.ps1` 的最新通过输出。
- 不覆盖客户现有项目文件；不执行删除、外部发布或生产变更。

## 兼容性

- PowerShell 脚本保持 ASCII 源码，以兼容 Windows PowerShell 5.1。
- Markdown 和规则文件使用严格 UTF-8。
- 不引入第三方运行依赖，除非客户明确要求并补充安装与回归验证。
