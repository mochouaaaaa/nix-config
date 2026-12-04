# Security

提供主机和用户安全能力，包括 GPG、sudo、桌面安全集成、秘密管理和持久化。`agenix/` 负责加密秘密的系统、用户和 Darwin 集成；`preservation.nix` 组合持久化相关能力。

密钥管理模块只描述密钥的解密和部署方式；加密文件及 rekey 数据仍由仓库的 secrets 配置管理。按需使用 `security.configured` 或对应 provider。
