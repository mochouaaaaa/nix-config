# Development Editors

集中维护开发编辑器与 IDE 的配置实现，包括 Neovim、VS Code、Neovide 和 JetBrains。语言集成可由 `development.languages` 组合，平台专属安装与桌面配置在各编辑器目录内区分。

此目录描述编辑器功能本身；用户是否选用语言由 Profile/Host 决定，是否有图形桌面影响 GUI 应用的安装方式，不应反向成为语言工具链的依赖。
