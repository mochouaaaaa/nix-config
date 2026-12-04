# Development Languages

每个文件定义一种语言或工具链的开发能力，目前包括 Go、Nix、Node.js、Python 和 Rust。语言 Aspect 负责相应编译器、格式化工具、语言服务器及编辑器集成。

在 Host 或 Profile 中选择语言即可组合相关配置；不需要再手动 include 同名 IDE。具体工具和编辑器设置以各语言模块实现为准。
