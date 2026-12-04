# macOS Defaults

按 macOS 系统设置区域拆分 `system.defaults` 和相邻系统选项：包括 Dock、Finder、键盘、登录窗口、网络、触控板及通用偏好。`customize.nix` 放置跨设置面板或暂未被专用选项覆盖的偏好。

所有内容都是 nix-darwin 系统配置；调整时应确认选项名称与当前 nix-darwin 版本兼容，并通过 Darwin Host 求值验证。
