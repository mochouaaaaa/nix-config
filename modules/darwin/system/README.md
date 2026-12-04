# Darwin System

集中放置只作用于 nix-darwin 系统的配置。当前系统默认值按 Dock、Finder、键盘、触控板、网络、登录窗口和通用偏好拆分在 `defaults/`。

文件中声明的 Aspect 需要由 Host 组合；避免把 macOS 系统选项误写成 Home Manager 用户选项。
