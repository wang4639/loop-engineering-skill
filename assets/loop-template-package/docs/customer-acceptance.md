# Customer Acceptance Guide

## 1. 自动验收

在交付包根目录运行：

```powershell
& ".\tests\Test-DeliveryPackage.ps1"
```

成功结果必须包含：

```text
TEMPLATE=READY_TO_CONFIG
EXAMPLE=COMPLETE_VALIDATED
INIT_DRY_RUN=PASS
CONFLICT_ZERO_WRITE=PASS
DELIVERY_DRY_RUN=PASS
DELIVERY_CONFLICT_ZERO_WRITE=PASS
CLEAN_DELIVERY=PASS
UTF8=PASS
LINKS=PASS
LOCAL_PATHS=PASS
SECRETS=PASS
DELIVERY_TEST_PASS
```

## 2. 人工验收

- [ ] README 能让首次接触者完成初始化。
- [ ] `使用说明.md` 含固定 AI 启动语和状态说明。
- [ ] 客户文件中没有创建者机器的绝对路径。
- [ ] 交付包不包含内部开发工作流目录、内部计划、日志或缓存。
- [ ] 模板包含通用规则、README、环境示例、忽略文件和完整 Loop 控制平面。
- [ ] 示例能展示从契约、任务、证据到 `COMPLETE` 的完整轨迹。
- [ ] 示例的 `交付版/` 与源工作区分离，且只含白名单中的客户文件。
- [ ] 模板把 `AC-DELIVERY` 设为完成状态的强制验收门。
- [ ] 未附加未经双方确认的开源许可证或对外联系方式。

## 3. 试运行

选择一个新的空目录运行初始化脚本，然后让 AI 阅读 `START-HERE.md`。在 AI 开始实质执行前，应看到它先建立项目契约和验收矩阵，而不是直接生成大量文件。结束时应看到源工作区保留过程证据，同时独立 `交付版/` 只含可交付成品。

## 4. 已知边界

- 模板不自动安装模型客户端或开发语言依赖。
- 模板不能保证未定义需求的“绝对完美”；它保证按已批准验收条件提供证据化交付。
- 具体项目的模型费用、外部权限和业务风险由项目契约与部署环境继续约束。
