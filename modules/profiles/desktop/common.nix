{ den, lib, ... }:
let
  isSession = aspect: builtins.isAttrs aspect && aspect ? __aspectChain;
  sessions = lib.filterAttrs (_: isSession) den.aspects.profiles.desktop.sessions;
  hosts = lib.concatMap builtins.attrValues (builtins.attrValues den.hosts);
  available = builtins.attrNames sessions;
in
{
  flake.desktopProfiles = {
    inherit available;
    enabled = builtins.listToAttrs (
      map (host: {
        inherit (host) name;
        value = builtins.filter (name: host.hasAspect sessions.${name}) available;
      }) (builtins.filter (host: host.class == "nixos") hosts)
    );
  };

  den.aspects.profiles.desktop.session = {
    nixos = _: { };
  };

  den.aspects.profiles.desktop.base = {
    includes = [
      den.aspects.profiles.cli.base
      den.aspects.desktop.base
      den.aspects.desktop.user
      den.aspects.hardware.desktop
    ];
    nixos = _: { };
    homeManager = _: { };
  };

  den.aspects.profiles.desktop.development = {
    includes = [
      den.aspects.profiles.workstation.development
    ];
  };
}
