{
  den.aspects.programs.desktop.communication.materialgram = {
    desktop-window-settings = [
      {
        hyprland.launch = {
          workspace = "special:tg";
          command = "materialgram";
        };
      }
      {
        id = "io.github.kukuruzka165.materialgram";
        hyprland.workspace = "special:tg";
        niri.effects.opacity = 0.85;
      }
      {
        umbriel.window_rule = {
          match.app_id = "^io[.]github[.]kukuruzka165[.]materialgram$";
          default_scratchpad = "tg";
          default_focused = true;
        };
      }
      {
        id = "io.github.kukuruzka165.materialgram";
        title = [
          "媒体查看器"
          "Media viewer"
        ];
        floating = true;
      }
    ];

    persistHome.directories = [
      ".local/share/materialgram"
      ".local/share/TelegramDesktop"
    ];

    homeManager =
      {
        pkgs,
        ...
      }:
      {
        home.packages = [
          pkgs.materialgram
        ];
      };
  };

}
