# Desktop

Linux 桌面配置按系统基础、用户体验、会话、组件和显示管理器拆分。`common/` 放置多个会话共享的桌面集成；`sessions/` 定义 Niri、Hyprland、KDE、COSMIC 与 Umbriel；`components/` 管理启动器和桌面 Shell；`display-managers/` 管理登录界面。`flatpak.nix` 提供 Flatpak 集成。

桌面组件与会话的 Aspect 组合及挂载关系见 [引用说明](./REFERENCES.md) 和 [流程图](./FLOWCHART.md)。

桌面基础不会代替用户选择桌面会话；Profile 负责组合基础、会话及可选应用。
