# Desktop Profiles

定义桌面基础、桌面会话以及应用类别 Profile。`common`、`sessions.*` 和 `apps.*` 分别处理桌面基础、会话选择与可选应用类别；`apps.selected` 接收类别名称列表，以便 Host 只启用需要的桌面应用。

Profile 只负责组合底层 `desktop/`、`programs/` 等能力。模块实现与各角色的完整用法见上级 [Profiles 文档](../README.md)。
