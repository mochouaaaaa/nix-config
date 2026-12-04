# 模块目录

本目录包含由 `import-tree` 加载的 Den Aspect 定义。Host 通过 `includes` 组合这些能力；模块负责实现功能，Profile 负责按使用场景组合功能。平台实现通常通过 `nixos`、`darwin`、`homeManager` 等 class 分开声明。

## 功能域

| 目录 | 职责 |
| --- | --- |
| [agents](./agents/README.md) | AI Agent 工具与 MCP 配置。 |
| [appearance](./appearance/README.md) | 字体、主题等外观基础能力。 |
| [aspects](./aspects/README.md) | 平台转发、Nix 能力和跨模块 Aspect/schema 辅助。 |
| [core](./core/README.md) | NixOS、Home Manager 的基础系统能力。 |
| [darwin](./darwin/README.md) | nix-darwin 系统设置与 macOS 集成。 |
| [desktop](./desktop/README.md) | Linux 桌面通用集成、桌面会话及其组件。 |
| [development](./development/README.md) | 语言工具链、IDE 与开发环境组合。 |
| [flake](./flake/README.md) | Flake 输出、检查、部署和开发环境。 |
| [hardware](./hardware/README.md) | Linux 硬件能力与设备规则。 |
| [hosts](./hosts/README.md) | 主机、用户、SSH、Git 和 Shell 基础配置。 |
| [profiles](./profiles/README.md) | CLI、桌面、工作站和服务器角色组合。 |
| [programs](./programs/README.md) | 浏览器、CLI、桌面软件、输入法和终端应用。 |
| [security](./security/README.md) | 系统安全、密钥和持久化相关能力。 |
| [services](./services/README.md) | 服务、数据库、DNS、代理与虚拟化。 |

## 组合约定

1. 功能实现在对应功能域中定义，并通过公开 Aspect 暴露。
2. 子功能集合由功能域中的 `configured` 或类别 Aspect 组合；Host 按需选择。
3. `profiles/` 提供使用场景级组合，不替代底层功能实现。
4. 主机硬件、磁盘、密钥和特有参数仍放在 `hosts/<用户>@<主机>/`。
5. 以实际 Nix 声明为准；文档描述目录职责，不保证某项功能已被任一 Host 启用。
