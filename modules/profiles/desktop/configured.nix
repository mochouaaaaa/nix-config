{ den, lib, ... }:
let
  sessions = {
    hyprland = {
      displayManager = "noctalia";
      loginSession = "hyprland-uwsm";
    };
    niri = {
      displayManager = "noctalia";
      loginSession = "niri-uwsm";
    };
    umbriel = {
      displayManager = "noctalia";
      loginSession = "umbriel";
    };
    kde = {
      displayManager = "sddm";
      loginSession = "plasma";
    };
    cosmic = {
      displayManager = "cosmic";
      loginSession = "cosmic";
    };
  };
in
{
  den.aspects.profiles.desktop = {
    configured =
      {
        session ? "hyprland",
        displayManager ? null,
        applications ? with den.aspects.profiles.desktop.apps; [
          inputs
          browsers
        ],
        ...
      }:
      assert lib.assertMsg (sessions ? ${session}) "Unknown desktop session: ${session}";
      let
        manager = lib.defaultTo sessions.${session}.displayManager displayManager;
      in
      {
        includes = [
          den.aspects.profiles.desktop.sessions.${session}
          (den.aspects.desktop.display-managers.selected { enabled = [ manager ]; })
        ]
        ++ applications;
        nixos =
          { lib, ... }:
          {
            boot.loader.grub.configurationName = lib.mkDefault "${session}-Desktop";
          }
          // lib.optionalAttrs (manager == "noctalia") {
            services.displayManager.noctalia-greeter.settings.session.default =
              lib.mkDefault
                sessions.${session}.loginSession;
          };
      };
  };
}
