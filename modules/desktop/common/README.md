# Desktop Common

提供多个 Linux 桌面会话共享的系统和用户集成，例如图形栈、XDG、默认应用、用户外观、媒体键、Keyring、文件管理器、电源和桌面启动集成。

模块按 `desktop.base`、`desktop.user` 或相应 provider 划分作用域；会话专属选项应放在 `sessions/<会话>/`，以免某项桌面实现污染其他会话。
