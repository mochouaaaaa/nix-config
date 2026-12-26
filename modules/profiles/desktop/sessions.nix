{
  config,
  den,
  lib,
  ...
}:
let
  definitions = [
    {
      name = "hyprland";
      label = "Hyprland";
      displayManager = "noctalia";
      loginSession = "hyprland-uwsm";
      supportsDisplays = true;
    }
    {
      name = "niri";
      label = "Niri";
      displayManager = "noctalia";
      loginSession = "niri-uwsm";
      supportsDisplays = true;
    }
    {
      name = "umbriel";
      label = "Umbriel";
      displayManager = "noctalia";
      loginSession = "umbriel";
      supportsDisplays = true;
    }
    {
      name = "kde";
      label = "KDE";
      displayManager = "sddm";
      loginSession = "plasma";
      supportsDisplays = false;
    }
  ];
  sessions = lib.listToAttrs (
    map (session: lib.nameValuePair session.name (removeAttrs session [ "name" ])) definitions
  );
  available = map (session: session.name) definitions;
in
{
  den.lib.desktopSessionDefinitions = definitions;

  flake.lib.desktopSessions = lib.mapAttrs (_: session: removeAttrs session [ "label" ]) sessions;
  flake.lib.desktopProfiles = {
    inherit available;
    enabled = lib.mapAttrs (
      _: system:
      let
        session = system.config.profiles.desktop.session or null;
      in
      lib.optional (session != null) session
    ) (config.flake.nixosConfigurations or { });
  };

  # Marker role: hasAspect counts it through inclusion, so it needs no class content.
  den.aspects.profiles.desktop.session = { };

  den.aspects.profiles.desktop.sessions = lib.genAttrs available (name: {
    includes = [
      den.aspects.profiles.desktop.base
      den.aspects.profiles.desktop.session
      den.aspects.desktop.sessions.${name}
    ];
  });

  den.aspects.desktop.sessions = lib.mapAttrs (_: session: {
    nixos.system.nixos.tags = [ "${session.label}-Desktop" ];
  }) sessions;
}
