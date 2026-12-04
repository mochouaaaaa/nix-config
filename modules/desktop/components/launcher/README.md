# Launcher

定义启动器能力的聚合入口和具体实现。`vicinae/` 包含 Vicinae 配置、扩展以及不同桌面会话的适配；其目录结构用于让启动器 Aspect 挂载相应会话配置。

组合启动器时引用 launcher Aspect，不应由 Host 手动追踪桌面模块名称并导入实现文件。
