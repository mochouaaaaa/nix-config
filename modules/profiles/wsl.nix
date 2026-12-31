{ den, ... }:
{
  flake-file.inputs.nixos-wsl = {
    url = "github:nix-community/NixOS-WSL/main";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  # WSL 本身由 den 的 wsl battery 提供：在 host 上设置 `wsl.enable = true;`，
  # battery 会导入 NixOS-WSL 模块并启用 wsl.enable。
  # 这里只放个人定制；`wsl` class 内容仅在 host.wsl.enable 时被路由到 nixos.wsl。
  den.aspects.profiles.wsl.base = {
    includes = with den.aspects; [
      profiles.base
    ];

    wsl = {
      wslConf.network.generateResolvConf = true;
      useWindowsDriver = true;
      startMenuLaunchers = true;
      usbip.enable = true;
      ssh-agent.enable = true;
    };

    nixos.networking.resolvconf.enable = false;
  };

  den.aspects.profiles.wsl.development.includes = with den.aspects; [
    profiles.wsl.base
    profiles.cli.system
    profiles.development
  ];
}
