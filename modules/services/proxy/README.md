# Proxy Services

定义代理服务类别及其选择入口。当前实现位于 `dae-mihomo/`，提供 Dae 和 Mihomo 相关服务选项与配置。

代理实现可能互斥或共享配置；由 Proxy 类别聚合与 Host 选择目标 provider，不要在多个 Host 中重复声明相同的服务内部配置。
