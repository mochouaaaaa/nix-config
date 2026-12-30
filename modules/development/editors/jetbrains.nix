{ den, ... }:
{
  den.aspects.development.editors.jetbrains = {
    desktop-window-settings = [
      {
        hyprland.window_rule = {
          match = {
            class = ".*jetbrains.*";
            title = "^win[0-9]+$";
          };
          no_initial_focus = true;
        };
      }
    ];

    persistHome.directories = [
      ".config/JetBrains"
      ".cache/JetBrains"
      ".local/share/JetBrains"
      ".config/.jetbra-free"
    ];

    includes = [
      (den.lib.policy.when ({ hasAspect, ... }: hasAspect den.aspects.profiles.desktop.session) {

        homeManager =
          {
            lib,
            pkgs,
            jetbrains-pkgs,
            ...
          }:
          lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
            home.packages = jetbrains-pkgs;
          };
      })
    ];
  };
}
