# Flake Outputs

拆分由 flake-parts 暴露的 Flake outputs，包括系统列表、包、应用、开发 Shell、检查、格式化器和部署目标。该目录提供仓库开发与自动化入口，不承载某台机器的系统配置。

修改输出时同步确认 `flake.nix` 的导入方式以及相应 `just` 任务、CI/检查依赖。
