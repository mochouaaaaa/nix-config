{
  den,
  inputs,
  lib,
  ...
}:
let
  available = [
    "hyprland"
    "niri"
    "umbriel"
    "kde"
    "cosmic"
  ];
  hosts = lib.concatMap builtins.attrValues (builtins.attrValues den.hosts);
in
{
  den.schema.host.options.desktop = {
    session = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum available);
      default = null;
      description = "Desktop session selected for this host.";
    };

    displays = lib.mkOption {
      type = lib.types.listOf (
        lib.types.submodule {
          options = {
            name = lib.mkOption {
              type = lib.types.str;
              description = "Monitor name as reported by the selected desktop session.";
            };
            mode = lib.mkOption {
              type = lib.types.str;
              description = "Monitor mode, including refresh rate when supported.";
            };
            scale = lib.mkOption {
              type = lib.types.number;
              description = "Monitor scale factor.";
            };
          };
        }
      );
      default = [ ];
      description = "Monitor modes and scale factors for the selected desktop session.";
    };
  };

  flake.lib.desktopProfiles = {
    inherit available;
    enabled = builtins.listToAttrs (
      map (host: {
        inherit (host) name;
        value = lib.optional (host.desktop.session != null) host.desktop.session;
      }) (builtins.filter (host: host.class == "nixos") hosts)
    );
  };

  # Marker role: hasAspect counts it through inclusion, so it needs no class content.
  den.aspects.profiles.desktop.session = { };

  den.aspects.profiles.desktop.base = {
    includes = [
      den.aspects.profiles.base
      den.aspects.core.console
      den.aspects.core.compat.wine
      den.aspects.desktop.user
      den.aspects.desktop.base
      den.aspects.hardware.desktop
    ];

    nixos =
      {
        host,
        lib,
        pkgs,
        ...
      }:
      lib.mkIf (builtins.hasAttr host.system inputs.nix-cachyos-kernel.legacyPackages) {
        nixpkgs.overlays = [ inputs.nix-cachyos-kernel.overlays.pinned ];

        # Prefer the desktop kernel when the server profile is also included.
        boot.kernelPackages = lib.mkOverride 900 pkgs.cachyosKernels.linuxPackages-cachyos-latest;

        # nix.settings = {
        #   extra-substituters = [ "https://cache.lantian.pub/lantian" ];
        #   extra-trusted-public-keys = [ "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ=" ];
        # };
      };
  };
}
