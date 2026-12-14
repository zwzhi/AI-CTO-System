# {{PROJECT_NAME}} Project State

- **Project ID**: `{{PROJECT_ID}}`
- **Tier**: `{{TIER}}`
- **Current Stage**: `{{STAGE}}`（`IDEA` / `DESIGN` / `DEVELOPMENT` / `PRODUCTION` / `MAINTENANCE`）
- **Updated At**: `{{DATE}}`

## 1. 当前运行基线

- **最新稳定版本 / Commit**：`{{HEAD_OR_VERSION}}`
- **服务与健康状态**：{{HEALTH_STATUS}}
- **测试基线**：{{TEST_BASELINE}}
- **备份与恢复演练**：{{BACKUP_STATUS}}

## 2. 尚未完成 / 待拍板 / 暂缓项

```text
examplePendingItem=WAITING_USER
exampleDeferredItem=WONT_FIX_FOR_NOW
```

## 3. 主要风险登记

| # | 风险 | 影响说明 | 缓解与触发阈值 |
|---|---|---|---|
| R1 | {{RISK_TITLE}} | {{RISK_IMPACT}} | {{RISK_MITIGATION}} |

## 4. 会话交接块（每次重要会话结束时覆写最顶部一块；恢复时先读此块再与磁盘核对）

- **会话日期**：`{{DATE}}`
  - **上一动作**：{{LAST_ACTION}}
  - **验证证据**：{{VERIFICATION_EVIDENCE}}
  - **未验证/限制**：{{LIMITATIONS}}
  - **唯一下一步**：{{UNIQUE_NEXT_ACTION}}
