# Programs

定义可组合的应用程序配置与安装方式，包括浏览器、CLI、桌面软件、输入法、Shell 和终端。多数功能通过 `programs.*.provides.*` 暴露，并可由类别聚合或 Profile 选择。

桌面应用按应用类别管理，桌面 Profile 负责选择类别；平台特有安装（如 Homebrew cask）保留在同一应用能力对应的平台实现中。
