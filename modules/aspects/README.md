# Aspects

存放 Den Aspect 的基础设施与跨模块辅助定义，不直接代表某个用户应用。

- `platforms.nix`：将 `hmLinux`、`hmDarwin` 等平台 class 配置转发至 Home Manager。
- `preservation.nix`：提供系统持久化相关的 Aspect 组合。
- `nix.nix`：Nix 配置相关的可复用 Aspect。
- `settings-type.nix`：注册并校验本仓库使用的设置数据类型。

新增转发或 schema 行为时，应保持平台 class 边界明确，避免在调用方重复判断操作系统。
