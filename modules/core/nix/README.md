# Nix

管理 Nix daemon、全局 Nix 配置、Nixpkgs 来源与 overlays，以及本仓库的辅助 `lib` 注入。该目录配置的是包管理器和构建环境，不是单个开发语言的工具链。

调整 Nixpkgs 输入或 overlay 时，应同时检查 Flake inputs、Host 平台以及求值检查的影响。
