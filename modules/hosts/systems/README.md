# Host System Features

提供由 Host 自定义属性驱动的系统能力。当前 `gpu.nix` 根据 Host 的 GPU 属性选择适当的驱动或性能配置，避免在 Profile 中对具体 GPU 品牌重复分支判断。
