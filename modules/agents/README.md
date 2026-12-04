# Agents

定义 AI Agent、命令行编码助手及 MCP 服务配置。此目录负责 Agent 工具本身的包、用户配置和服务端连接；通用 CLI 基础工具仍属于 `programs/cli/`。

- `codex.nix`、`antigravity.nix`：Agent 客户端配置。
- `mcp.nix`：MCP Server 及客户端连接配置。
- `default.nix`：Agent 相关能力的聚合入口。

由 Host 或 Profile 选择相应 Aspect；密钥内容和凭证不应写入明文配置。
