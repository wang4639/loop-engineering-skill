# Delivery Boundary

## 1. 两类目录

- 源工作区：示例根目录，保存 Loop 控制和构建来源。
- 客户交付目录：`交付版/`，只保存客户可读的完成示例。

## 2. 允许清单

- 清单文件：`_loop/DELIVERY-MANIFEST.txt`
- 允许内容：`README.md`、`DELIVERABLE.md`

## 3. 构建命令

```powershell
& ".\scripts\Build-DeliveryPackage.ps1" -Destination ".\交付版"
```

## 4. 固定禁入项

Agent 控制文件、内部计划、真实环境文件、数据库、缓存、日志、运行产物和本机绝对路径均不得进入交付目录。

## 5. 交付验收

- 产品验证：在 `交付版/` 检查 `README.md`、`DELIVERABLE.md` 和三个规定标题。
- 泄漏扫描：模板验证器检查固定禁入项、疑似密钥和本机用户路径。
- 成功签名：`COMPLETE_VALIDATED`。
