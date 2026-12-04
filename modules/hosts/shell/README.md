# Host Shells

管理用户 Shell 的程序设置、别名、插件和配置文件。Shell 实现按 Shell 名称隔离；通用 SSH、Git 与 Host 基础定义位于 `modules/hosts/` 上层。

只有所选 Shell 的 Home Manager 配置会作用于用户环境；系统默认 Shell 的设置需按对应系统 class 配置。
