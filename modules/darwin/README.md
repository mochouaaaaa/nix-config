# Darwin

存放 nix-darwin 系统级配置和 macOS 专属集成。`env.nix` 配置 macOS 开发 SDK 环境变量，`homebrew.nix` 管理 Homebrew 与 macOS 软件来源，`security.nix` 配置系统安全选项；`system/defaults/` 按 macOS 设置类别拆分系统默认值。

此目录属于 Darwin 系统 class。Home Manager 用户配置应继续使用 `homeManager` 或 `hmDarwin` class，并放在对应功能域，避免将用户级配置混入系统模块。
