> **语言 / Language**: 简体中文 | [English](./en/KN-AI-002-reasoning-effort-and-multimodal-dimension-guardrails.md)

# KN-AI-002：推理大模型网关超时预算与多模态最小像素护栏

- **状态：** `CANDIDATE`
- **分类：** `AI`
- **适用范围：** 接入推理型大模型（如火山方舟 `doubao-seed-2.1-pro` 等）及多模态图片输入（`image_url`）的 Web/Agent 应用
- **提炼来源：** 同步 HTTP 聊天与结构化提取在反向代理 60s 窗口内频繁超时，以及极小图片触发上游 `HTTP 400 InvalidParameter` 复盘（已脱敏）

## 1. 真实痛点与反模式

- 推理型模型默认开启高思考深度（`low/medium/high`），在结构化长 JSON 输出场景下响应常突破 `60s`，直接触发 Nginx `proxy_read_timeout 60s` 报 504；
- 多模态视觉接口往往对图片宽高有硬下限（如豆包要求 `>= 14×14 px`），用户粘贴网页里的微小装饰像素图或异常文件时直接返回 `HTTP 400`，若无校验与退路会整轮报错中断对话；
- 上游模型偶发返回顶层 JSON 数组 `[...]` 而非对象 `{...}`，导致后续 `data.get(...)` 抛出未捕获 `AttributeError`（HTTP 500）。

## 2. 确定性工程解法

1. **实时同步链路显式控推理预算**：在同步 Web 请求中显式传 `reasoning_effort="minimal"`（对不支持该字段的兼容网关遇到 `400` 时自动剔除重试），并配合精炼字段长度提示与显式 `max_tokens` 控制，将单次请求稳在 `5–25s`；
2. **双端图片预校验 + 400 纯文本兜底**：前端用 `<canvas>` 过滤 `< 24×24 px` 噪点图并压缩至 `<= 1440px` JPEG（同时对齐 Nginx `client_max_body_size >= 8m;`）；后端零依赖解析 PNG/JPG/WebP 文件头校验魔数与 `>= 16×16 px`；调用多模态模型遇 `HTTP 400` 时自动剥离图片块退回纯文本重试；
3. **严格对象契约校验**：JSON 解析后立即断言 `isinstance(parsed, dict)`，异常统一包装为可降级上游错误，严禁透出未捕获 `AttributeError`。

## 3. 验收与防呆检查项

- [ ] 同步聊天/提取是否已实测端到端耗时远低于反向代理 `proxy_read_timeout`？
- [ ] 上传 `<16×16` 像素图片、超大体积图片与上游返回非对象 JSON 时，系统是否均能优雅提示或降级而无 500 报错？
