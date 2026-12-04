# Mochou 的 Nix 配置

这是一个基于 **Nix Flakes、flake-parts、Den 和 Home Manager** 的多主机配置仓库，统一管理 NixOS、nix-darwin 与 Home Manager 环境。

仓库采用 **Aspect（功能切面）** 组织配置：模块在 `modules/` 中声明和注册，各 Host 根据平台与设备职责组合所需功能。配置覆盖 Linux 桌面、macOS、WSL 和远程 NixOS 主机。

> 本仓库主要服务于个人设备和当前硬件环境。复用或部署前，请先检查 Host 定义、硬件与磁盘配置、平台差异以及密钥设置。

## 主机概览

| Host            | 平台            | 系统类型   | 用途                        |
| --------------- | --------------- | ---------- | --------------------------- |
| `mochou@nixos`  | `x86_64-linux`  | NixOS      | Linux 桌面                  |
| `mochou@remote` | `x86_64-linux`  | NixOS      | 用于远程安装与部署目标      |
| `mochou@wsl`    | `x86_64-linux`  | NixOS-WSL  | Windows Subsystem for Linux |
| `mochou@darwin` | `x86_64-darwin` | nix-darwin | macOS                       |

Host 目录采用 `<username>@<hostname>` 命名，具体配置位于 [hosts/](./hosts/)。

## 项目结构

```text
.
├── flake.nix          # Flake 入口、inputs 与模块系统装配
├── flake.lock         # 锁定的 Flake inputs
├── justfile           # 检查、构建、切换、部署与维护任务
├── hosts/             # 各设备的 Host 定义与硬件差异
├── lib/               # Host 注册及配置辅助逻辑
├── modules/           # Den Aspects 与可复用功能模块
├── docs/              # 安装和远程部署操作文档
├── pkgs/              # 自定义包
└── secrets/           # 加密密钥及 rekey 相关数据
```

## 架构与模块组织

- **Flake 入口**：由 `flake-parts` 创建 Flake，导入 Den 的 Flake 模块，并通过 `import-tree` 发现和加载 `modules/` 下的模块。
- **Aspect 注册**：功能模块以 Den Aspect 的形式声明，将配置能力按职责拆分，而不是将所有配置集中到单个 Host 文件中。
- **Host 组合**：Host 定义平台、设备差异和需要启用的功能；通用能力由可复用 Aspect 提供。
- **依赖转发**：使用模块组合与 `forward` 转发已有能力，减少调用方重复判断平台、手动导入实现模块的情况。
- **平台边界**：NixOS、nix-darwin 和 Home Manager 的配置职责保持区分；跨平台复用应由明确的公共层承担。
- **依赖管理**：Flake inputs 统一声明并由 `flake.lock` 固定版本。

模块目录及职责以代码中的 Aspect 定义为准。桌面模块的组合关系和引用路径见 [桌面模块引用说明](./modules/desktop/REFERENCES.md) 与 [桌面模块 Mermaid 流程图](./modules/desktop/FLOWCHART.md)。

`modules/` 下各功能域的目录索引与职责说明见 [模块文档索引](./modules/README.md)。

## 功能概览

以下是仓库涉及的主要功能域，实际启用情况由各 Host 的模块组合决定。

| 类别                    | 组件 / 能力                                                                                                                                                   |
| ----------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **系统平台**            | [NixOS](https://nixos.org/)、[nix-darwin](https://github.com/nix-darwin/nix-darwin)、[Home Manager](https://github.com/nix-community/home-manager)、NixOS-WSL |
| **桌面环境与合成器**    | [Hyprland](https://hypr.land/)、[Niri](https://github.com/YaLTeR/niri)、[KDE Plasma](https://kde.org/)、[COSMIC](https://system76.com/cosmic)                 |
| **桌面 Shell 与启动器** | [Noctalia](https://github.com/noctalia-dev/noctalia)、Umbriel、[Vicinae](https://github.com/vicinaehq/vicinae)                                                |
| **终端与输入**          | [Kitty](https://github.com/kovidgoyal/kitty)、Rime                                                                                                            |
| **开发工具**            | Go、Node.js、Python、Rust、[Visual Studio Code](https://code.visualstudio.com/)、Neovim                                                                       |
| **应用程序**            | 浏览器、API 与数据库客户端、音频、通信、邮件、媒体、笔记、远程连接和办公软件                                                                                  |
| **AI Agent**            | Codex、Claude Code、OpenCode、Gemini CLI 等                                                                                                                   |
| **密钥管理**            | [agenix](https://github.com/ryantm/agenix) 与 [agenix-rekey](https://github.com/oddlama/agenix-rekey)                                                         |
| **持久化**              | [preservation](https://github.com/nix-community/preservation)                                                                                                 |
| **Flake 基础设施**      | [flake-parts](https://github.com/hercules-ci/flake-parts)、[Den](https://github.com/denful/den)、[import-tree](https://github.com/vic/import-tree)            |

## 常用命令

仓库使用 [Just](https://just.systems/) 提供统一任务入口。运行 `just` 可查看当前平台可用的配方。

```bash
just check          # 求值 Flake checks（不构建 derivations）
just fmt            # 格式化 Nix 文件
just lint           # 运行 statix 与 deadnix
just eval           # 求值当前平台选中的 Host
just build          # 构建当前 Host，不激活
just switch         # 构建并激活当前 Host
just hosts          # 列出仓库中的 Host
just diagrams       # 生成所有 Host 的 Aspect Mermaid 源文件与 SVG 引用图
```

可通过 `NH_HOST` 选择目标 Host，通过 `NH_FLAKE` 指定仓库路径，例如：

```bash
NH_HOST=mochou@darwin just eval
NH_FLAKE=/path/to/nix-config just check
```

远程主机首次安装与日常更新是不同流程：

- [NixOS 安装指南](./docs/installation.md)：使用 nixos-anywhere 与 Disko 安装或重装远程主机。该流程会重新分区并格式化目标磁盘。
- [NixOS 远程部署](./docs/remote-deployment.md)：对已安装主机执行日常系统部署，不运行 Disko。

## 文档索引

- [模块文档索引](./modules/README.md)：各功能域、主要子模块及其职责说明。
- [桌面模块引用说明](./modules/desktop/REFERENCES.md)：桌面模块入口、Aspect 组合与引用边界。
- [桌面模块 Mermaid 流程图](./modules/desktop/FLOWCHART.md)：桌面模块之间的连接关系可视化。
- [NixOS 安装指南](./docs/installation.md)：远程主机首次安装、磁盘核验与重装。
- [NixOS 远程部署](./docs/remote-deployment.md)：Linux / macOS 部署方式与 Just 参数。

## 参考资料

- [Nix](https://nixos.org/)
- [Nix Flakes](https://nix.dev/concepts/flakes.html)
- [flake-parts](https://github.com/hercules-ci/flake-parts)
- [Den](https://github.com/denful/den)
- [import-tree](https://github.com/vic/import-tree)
- [Home Manager](https://github.com/nix-community/home-manager)
- [nix-darwin](https://github.com/nix-darwin/nix-darwin)

本仓库主要用于个人设备配置与学习参考。
