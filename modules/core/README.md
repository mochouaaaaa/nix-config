# Core

定义系统与 Home Manager 共用的基础配置，包括 Nix、会话环境、系统工具、兼容层和 Home Manager 集成。这里放置主机运行基础设施，不放具体桌面会话、应用或服务。

子目录按职责拆分：`boot/` 管理引导，`compat/` 管理兼容运行环境，`dotfiles/` 管理配置文件集成，`home-manager/` 管理 HM 接入，`nix/` 管理 Nix 本身，`session/` 管理用户会话环境，`system/` 管理通用系统选项。`variables.nix` 定义共享变量。

各配置通过 `core` Aspect 暴露；平台实现使用对应的 NixOS、Darwin 或 Home Manager class。
