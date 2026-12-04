# Desktop Sessions

定义完整桌面会话的系统安装和 Home Manager 用户配置。当前会话包括 COSMIC、Hyprland、KDE、Niri 和 Umbriel；每个会话目录按 `nixos.nix` 与 `home-manager.nix` 等作用域拆分。

会话配置描述“使用哪个桌面及如何配置它”，Profile 决定 Host 启用哪个会话；通用基础配置位于 `desktop/common/`。
