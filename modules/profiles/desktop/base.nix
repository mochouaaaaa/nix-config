{
  den,
  inputs,
  ...
}:
let
  available = map (session: session.name) den.lib.desktopSessionDefinitions;
in
{
  flake-file.inputs.nix-cachyos-kernel.url = "git+https://gh-proxy.com/https://github.com/xddxdd/nix-cachyos-kernel.git?ref=release&shallow=1";

  den.aspects.profiles.desktop.base = {
    includes = [
      den.aspects.profiles.base
      den.aspects.core.console
      den.aspects.core.compat.wine
      den.aspects.desktop.user
      den.aspects.desktop.base
      den.aspects.desktop.services.ddc
      den.aspects.desktop.services.geoclue
      den.aspects.desktop.services.power
      den.aspects.desktop.services.printing
      den.aspects.desktop.services.sysprof
      den.aspects.desktop.services.xserver
      den.aspects.hardware.desktop
    ];

    nixos =
      {
        host,
        lib,
        pkgs,
        ...
      }:
      {
        options.profiles.desktop.session = lib.mkOption {
          type = lib.types.nullOr (lib.types.enum available);
          default = null;
          description = "Desktop session selected by profiles.desktop.configured.";
        };
        config = lib.mkIf (builtins.hasAttr host.system inputs.nix-cachyos-kernel.legacyPackages) {
          nixpkgs.overlays = [ inputs.nix-cachyos-kernel.overlays.pinned ];

          # Prefer the desktop kernel when the server profile is also included.
          boot.kernelPackages = lib.mkOverride 900 pkgs.cachyosKernels.linuxPackages-cachyos-latest;
        };
      };
  };
}
