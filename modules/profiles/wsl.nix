{ den, ... }:
{
  den.aspects.profiles.wsl = {
    includes = with den.aspects; [
      wsl
      linux
      core
      profiles.cli.full
      development.editors.vscode
    ];

    excludes = with den.aspects; [
      core.boot.provides.limine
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
