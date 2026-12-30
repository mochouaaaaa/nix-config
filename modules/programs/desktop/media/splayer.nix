{
  den.aspects.programs.desktop.media.splayer = {

    desktop-window-settings = [
      {
        id = "SPlayer";
        hyprland.workspace = "special:music";
      }
      {
        umbriel.window_rule = {
          match.app_id = "^SPlayer$";
          default_scratchpad = "music";
          default_focused = true;
        };
      }
    ];

    persistHome.directories = [ ".config/SPlayer" ];

    homeManager = { pkgs, ... }: {

      home.packages = with pkgs; [
        splayer-next
      ];

    };
  };

}
