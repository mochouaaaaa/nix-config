# Services

提供可选系统服务及其组合入口，包括网络服务、数据库、DNS、监控、代理和虚拟化。服务通过各自 provider 暴露，由 Host/Profile 按需启用；不要仅因模块存在就默认安装或启动服务。

`configured` 聚合器和 `workloads` Profile 负责选择具体服务，服务参数及主机差异按功能模块和 Host 边界放置。
