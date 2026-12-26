{
  den.aspects.programs.desktop.gaming.steam = {
    desktop-window-settings = [
      {
        niri.window-rule._children = [
          {
            match._props = {
              app-id = "^steam$";
              title = ''^notificationtoasts_\d+_desktop$'';
            };
          }
          {
            default-floating-position._props = {
              x = 10;
              y = 10;
              relative-to = "bottom-right";
            };
          }
        ];
      }
      {
        hyprland.window_rule = {
          match.class = "^steam_app_[0-9]+$";
          rounding = 10;
          float = true;
          immediate = true;
          idle_inhibit = "always";
        };
      }
      {
        id = "steam";
        title = "Friends List";
        floating = true;
      }
    ];

    persistHome.directories = [
      ".local/share/Steam"
      ".steam"
    ];

    nixos =
      { pkgs, ... }:
      {
        hardware.steam-hardware.enable = true;

        programs.steam = {
          enable = true;
          gamescopeSession.enable = false;
          fontPackages = [ pkgs.wqy_zenhei ];
          protontricks.enable = true;

          # Use extraPackages to extend the FHS environment.
          extraPackages = with pkgs; [
            source-sans
            source-serif
            source-han-sans
            source-han-serif
            pipewire
            libkrb5
            keyutils
          ];
        };
      };
  };

}
