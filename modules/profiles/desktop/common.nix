{ den, lib, ... }:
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
      den.aspects.desktop.user
      den.aspects.desktop.base
      den.aspects.hardware.desktop
    ];
  };
}
