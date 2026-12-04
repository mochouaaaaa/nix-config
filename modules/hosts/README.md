# Hosts

定义所有主机和用户可复用的基础能力，包括主机/用户集成、SSH、Git、OpenSSH 与 Shell。`shell/` 管理 Fish、Zsh 等用户 Shell 配置，`systems/` 管理按主机属性选择的系统能力（例如 GPU）。

该目录不替代 `hosts/<用户>@<主机>/`：硬件、磁盘、网络地址和密钥等具体主机数据仍保留在 Host 目录。
