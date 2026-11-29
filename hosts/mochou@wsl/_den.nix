{ den, ... }:
{
  excludes = [ den.aspects.hardware._.kvm ];

  includes = with den.aspects; [
    wsl
    linux
    core
    profiles.cli.full
    programs.editors.vscode

    ({ user }: {
      nixos.wsl.defaultUser = user.userName;
    })
  ];

  nixos = { host, ... }: {
    networking.hostName = host.hostName;
    nixpkgs.hostPlatform = host.system;
    wsl.enable = true;
    wsl.useWindowsDriver = true;
    wsl.startMenuLaunchers = true;
    wsl.usbip.enable = true;
    wsl.ssh-agent.enable = true;
    networking.resolvconf.enable = false;
    programs.nix-ld.enable = true;
  };
}
