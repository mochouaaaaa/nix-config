# Development

按开发工作流组织语言、编辑器和 IDE 配置。`languages/` 定义语言工具链，`editors/` 定义 Neovim、VS Code、Neovide 与 JetBrains 配置；`development.languages { languages = [...]; }` 将选定语言能力与相应 IDE 配置组合。

语言工具链不依赖图形桌面。无桌面时可启用语言和终端编辑器配置；GUI IDE 是否安装由平台和桌面条件控制，而不是要求 Host 额外重复 include 一个 IDE Profile。
