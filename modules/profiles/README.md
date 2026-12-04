# Profiles

Profile 是面向使用场景的组合层。底层能力仍由 `modules/` 中的功能模块实现；Host 选择角色并组合主机专属设置。

## CLI

- `profiles.cli.base`：Git 与基础命令行工具。
- `profiles.cli.interactive`：基础 CLI、Tmux、导航和交互工具。
- `profiles.cli.development`：交互式 CLI、Direnv 与 Neovim。
- `profiles.cli.system`：基础 CLI、SSH 和系统管理工具。
- `profiles.cli.full`：开发与系统 CLI 角色组合。

## Desktop

- `profiles.desktop.base`：桌面基础集成、桌面用户默认值和相关硬件能力。
- `profiles.desktop.development`：桌面开发工具及 IDE 应用。
- `profiles.desktop.apps.*`：按浏览器、通信、办公、笔记、媒体、音频、游戏、远程、邮件、API 客户端、数据库和 Flatpak 分类的应用角色。
- `profiles.desktop.apps.selected { enabled = [ ... ]; }`：按名称选择应用类别；空列表不添加应用。
- `profiles.desktop.sessions.*`：选择具体桌面会话，不隐式引入工作站角色。
- `profiles.desktop.full`：桌面基础和完整应用类别集合。

## Workstation

- `profiles.workstation.base`：基础 CLI、VS Code 和 Kitty。
- `profiles.workstation.development`：工作站基础、开发 CLI 和选定的语言工具链。
- `profiles.workstation.system`：工作站基础和系统管理 CLI。
- `profiles.workstation.remote`：工作站基础和远程桌面工具。
- `profiles.workstation.full`：开发、系统和远程工作站角色组合。

开发语言由 `development.languages` 选择；桌面 Profile 负责决定 GUI IDE 的安装，不要求语言工具链依赖桌面。

## Server

- `profiles.server.base`：基础主机配置和系统 CLI，不默认启用服务。
- `profiles.server.deployment`：服务器基础和 OpenSSH。
- `profiles.server.monitoring`：Prometheus Node Exporter。
- `profiles.server.database.postgresql`：PostgreSQL 服务。
- `profiles.server.workloads { services = [ ... ]; databases = [ ... ]; containers = [ ... ]; }`：按名称选择服务、数据库和虚拟化 provider；列表默认空。

示例：

```nix
includes = with den.aspects; [
  profiles.server.deployment
  profiles.server.monitoring
  (profiles.server.workloads {
    databases = [ "postgresql" ];
    containers = [ "podman" ];
  })
];
```

磁盘、秘密、网络地址和硬件等主机差异仍应放在 `hosts/<用户>@<主机>/`。

## WSL

`profiles.wsl` 提供 WSL 集成、Linux/Core 配置、完整 CLI 和 VS Code；不启用 Limine 或 KVM 硬件配置，因为 WSL 管理自身启动过程且不是宿主虚拟化主机。

## 组合原则

1. 功能模块实现具体能力。
2. 功能聚合 Aspect 暴露相关能力集合。
3. Profile 按使用场景组合功能。
4. Host 选择 Profile 并补充机器专属配置。

`_.` namespace 是角色聚合使用的私有功能面，不作为 Host 的公开引用入口。各 Profile 的实际组合以 Nix 定义为准。
