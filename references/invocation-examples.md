# Invocation Examples

## 推荐的一句话调用

只要给出“目标 + 路径”即可：

```text
用 Loop Engineering 在 D:\Projects\invoice-assistant 做一个给小商家用的发票整理工具，支持导入 CSV、检查重复发票，并生成可直接交付的 Windows 版。
```

也可以在已经打开的项目目录中说：

```text
这个项目用 loop 模式直接做完，最后给我独立交付版和完整验证结果。
```

恢复中断项目：

```text
继续 D:\Projects\invoice-assistant 的 Loop 项目，从保存状态恢复，不要从头重做。
```

明确时间盒：

```text
用 Loop Engineering 在 D:\Projects\prototype 做这个原型，最多工作 90 分钟；到点保存现场和下一步。
```

## 应触发的意图

- 用户明确提到 `Loop Engineering`、`loop 模板`、`loop 模版`、`受控 loop`；
- 用户要把一个新项目自主推进到可验证交付，而不是只要建议或计划；
- 用户要求项目契约、证据化验收、可恢复状态和独立干净交付版；
- 用户要恢复一个已经含 `_loop/LOOP-STATE.md` 的项目。

## 不应触发的近似场景

- “解释 Python 的 for loop 和 while loop”；
- “修一下这个函数里的无限循环”；
- “只评审这个项目计划，不要改文件”；
- “改一个按钮颜色”这类没有要求建立或恢复完整项目协议的一次性小改动；
- 单纯询问 Loop Engineering 的概念、优缺点或行业新闻。

这些场景可能需要普通解释、诊断、代码修改或研究，但不应初始化 Loop 控制平面。
