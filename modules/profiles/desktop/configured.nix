{ den, lib, ... }:
let
  sessions = lib.listToAttrs (
    map (
      session: lib.nameValuePair session.name (removeAttrs session [ "name" ])
    ) den.lib.desktopSessionDefinitions
  );
  available = map (session: session.name) den.lib.desktopSessionDefinitions;

  selectApplications =
    session: applications:
    let
      defaultApplications = {
        desktop-shell = null;
        launcher = null;
        email = "stamp";
      };
      unknown = builtins.attrNames (removeAttrs applications (builtins.attrNames defaultApplications));
      inherit (defaultApplications // applications) desktop-shell launcher email;
      enabled = name: lib.optional (name != null && name != "") name;
      invalidComponents = builtins.attrNames (
        lib.filterAttrs (_: value: value != null && !builtins.isString value) applications
      );
      shell = den.lib.selectAspects {
        path = [
          "desktop"
          "shell"
        ];
        enabled = enabled desktop-shell;
      };
      launchers = den.aspects.desktop.launcher.selected { enabled = enabled launcher; };
      mail = den.aspects.programs.desktop.email.selected { enabled = enabled email; };
      supportsSession = app: builtins.isAttrs app && lib.hasAttr session app;
      withSession = app: [ app ] ++ lib.optional (supportsSession app) app.${session};
    in
    assert lib.assertMsg (
      unknown == [ ]
    ) "Unknown desktop application components: ${lib.concatStringsSep ", " unknown}.";
    assert lib.assertMsg (invalidComponents == [ ])
      "Desktop application components must be strings or null: ${lib.concatStringsSep ", " invalidComponents}.";
    # Shells opt in per session; a launcher can also run without an integration.
    lib.concatMap withSession (lib.filter supportsSession shell ++ launchers.includes) ++ mail.includes;
in
{
  den.aspects.profiles.desktop.configured =
    {
      session ? "hyprland",
      displayManager ? null,
      displays ? [ ],
      applications ? { },
      ...
    }:
    assert lib.assertMsg (builtins.isString session) "Desktop session must be a string.";
    assert lib.assertMsg (
      sessions ? ${session}
    ) "Unknown desktop session '${session}'. Available: ${lib.concatStringsSep ", " available}.";
    assert lib.assertMsg (
      displayManager == null || builtins.isString displayManager
    ) "displayManager must be a string or null.";
    assert lib.assertMsg (builtins.isAttrs applications) "applications must be an attribute set.";
    let
      manager = lib.defaultTo sessions.${session}.displayManager displayManager;
    in
    lib.warnIf (displays != [ ] && !sessions.${session}.supportsDisplays)
      "Desktop session '${session}' does not support configured displays; the display settings are ignored."
      {
        includes = [
          den.aspects.profiles.desktop.sessions.${session}
          (den.aspects.desktop.display-managers.selected { enabled = [ manager ]; })
        ]
        ++ selectApplications session applications;
        homeManager.profiles.desktop.displays = displays;
        nixos = {
          profiles.desktop.session = session;
        }
        // lib.optionalAttrs (manager == "noctalia") {
          services.displayManager.noctalia-greeter.settings.session.default =
            lib.mkDefault
              sessions.${session}.loginSession;
        };
      };
}
