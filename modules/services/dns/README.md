# DNS

定义 DNS 服务类别及 `configured` 选择入口。当前 DNS 实现集中在 `mosdns/`，其中配置、上游、规则、序列和过滤器拆分为独立文件。

DNS 服务只应由明确需要提供 DNS 的 Host 启用；客户端解析器设置与 DNS 服务端配置不是同一职责。
