# Delivery Boundary

## 1. 两类目录

- 源工作区：项目根目录。这里允许存在 `_loop`、Agent 规则、任务卡、证据和内部计划。
- 客户交付目录：{{REQUIRED: project-relative or approved absolute delivery directory}}

客户交付目录是唯一可以直接压缩、交给客户或上传的目录。源工作区本身不是客户交付物。

## 2. 允许清单

- 清单文件：`_loop/DELIVERY-MANIFEST.txt`
- 清单规则：每行一个相对源工作区的普通文件或目录；空行和 `#` 注释忽略。
- 配置完成后必须移除 `__CONFIGURE_DELIVERY_ALLOWLIST__` 标记。
- 不允许绝对路径、父目录跳转、通配符、链接或重解析点。

## 3. 构建命令

```powershell
& ".\scripts\Build-DeliveryPackage.ps1" -Destination "{{REQUIRED: exact delivery path}}"
```

构建器先完成全部路径、冲突、生成物、密钥和本机路径预检，再开始复制。目标目录必须不存在或为空；发现冲突时零写入。构建器不删除、不清空、不覆盖。

## 4. 固定禁入项

- `_loop`、`START-HERE.md`、`AGENTS.md`、通用 Agent 规则和内部计划目录；
- `.git`、真实 `.env`、私钥、令牌、密码和生产凭据；
- 数据库、缓存、日志、运行产物、依赖安装目录和系统文件；
- 创建者机器的绝对用户路径；
- 未经授权的客户数据、个人信息和外部发布配置。

## 5. 交付验收

- 产品验证命令：{{REQUIRED: exact command run from delivery root}}
- 泄漏扫描命令/方法：{{REQUIRED: exact deterministic check}}
- 成功签名：{{REQUIRED: exact expected output}}

只有产品验证、泄漏扫描和交付目录结构都通过，`AC-DELIVERY` 才能标记为 `PASS`。
