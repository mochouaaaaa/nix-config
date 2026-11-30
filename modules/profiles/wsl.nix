{ den, ... }:
{
  den.aspects.profiles.wsl = {
    includes = with den.aspects; [
      wsl
      linux
      core
      profiles.cli.full
      programs.editors.vscode
    ];

    excludes = with den.aspects; [
      core._.boot-loader-limine
      hardware._.kvm
    ];

    nixos = {
      wsl = {
        enable = true;
        useWindowsDriver = true;
        startMenuLaunchers = true;
        usbip.enable = true;
        ssh-agent.enable = true;
      };
      networking.resolvconf.enable = false;
      programs.nix-ld.enable = true;
    };
  };
}
