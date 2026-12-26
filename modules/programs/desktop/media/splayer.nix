{
  den.aspects.programs.desktop.media.splayer = {

    desktop-window-settings = [
      {
        id = "SPlayer";
        hyprland.workspace = "special:music";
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
