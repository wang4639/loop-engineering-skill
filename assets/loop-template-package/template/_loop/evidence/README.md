# Evidence Records

本目录保存能让其他人复查验收结论的证据。证据用于支持验收，不用于堆积全部工具输出。

## 每份证据必须包含

```markdown
# Evidence: EV-001

- Acceptance ID: AC-1
- Generated at: 2026-01-01T12:00:00+08:00
- Relevant artifact version/time: ...
- Method or command: ...
- Expected: ...
- Observed: ...
- Result: PASS | FAIL
- Raw output or artifact path: ...
- Limitations: NONE | ...
```

## 规则

- 证据必须对应一个验收 ID，并能复现或人工复查。
- 证据结论必须来自实际运行或观察，不得伪造预期输出。
- 影响交付物的修改发生后，相关旧证据标记为过期并重新生成。
- 大日志保存为独立文件；状态中只记录路径、结论和关键错误指纹。
- 不保存密钥、令牌、隐私数据、完整敏感日志或模型私密思维链。
