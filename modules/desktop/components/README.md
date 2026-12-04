# Desktop Components

提供可组合的桌面组件，而非完整桌面会话。当前主要包含 `launcher/` 启动器和 `desktop-shell/` 桌面 Shell；组件可为不同会话提供独立配置，并由会话 Aspect 自动挂接对应实现。

组件的安装、用户配置和会话绑定分别按其实际作用域声明；不要用全局桌面会话判断替代组件自身的 Aspect 组合。
