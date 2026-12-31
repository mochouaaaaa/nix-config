{ den, inputs, ... }:
{
  flake-file.inputs.plasma-manager = {
    url = "github:nix-community/plasma-manager";
    inputs.nixpkgs.follows = "nixpkgs";
    inputs.home-manager.follows = "home-manager";
  };

  den.aspects.desktop.sessions.kde = { lib, ... }: {
    includes = [ den.aspects.desktop.default-apps ];

    persistHome.directories = [
      ".local/state/kos-settings"
    ];

    homeManager = {
      imports = [ inputs.plasma-manager.homeModules.plasma-manager ];

      qt.enable = lib.mkForce false;

      programs.plasma = {
        enable = true;
        immutableByDefault = true;
        overrideConfig = true;
        configFile = {
          kdeglobals = {
            General = {
              TerminalApplication = "kitty --single-instance";
              TerminalService = "kitty.desktop";
            };
            KDE = {
              AutomaticLookAndFeel = true;
            };
          };
          kwalletrc = {
            KSecretD = {
              Enabled = false;
            };
          };
          kwinrc = {
            "Effect-kos_dock_window_animation".AnimationStyle = "scale";
            "Plugins".kos_context_menu_inputEnabled = true;
            "Plugins".glassEnabled = true;
            "Plugins".kos_dock_window_animationEnabled = true;
            "org.kde.kdecoration2".ButtonsOnRight = "";
          };
        };
        startup.desktopScript.remove-default-panels = {
          text = ''
            panels().forEach(panel => panel.remove());
          '';
          runAlways = true;
        };
      };
    };
  };
}
