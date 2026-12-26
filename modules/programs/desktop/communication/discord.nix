{
  den.aspects.programs.desktop.communication.discord = {
    desktop-window-settings = [
      {
        id = [
          "discord"
          "vesktop"
        ];
        hyprland.workspace = "special:wechat";
      }
    ];

    noctalia-templates = {
      community_ids = [ "discord" ];
    };

    persistHome.directories = [ ".config/vesktop" ];

    homeManager =
      {
        pkgs,
        ...
      }:
      {

        programs.discord = {
          enable = true;
          package = pkgs.vencord;
        };

        programs.vesktop.enable = true;

      };
  };

}
