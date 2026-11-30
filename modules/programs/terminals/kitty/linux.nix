{
  den.aspects.linux.homeManager =
    {
      lib,
      pkgs,
      config,
      ...
    }:
    let
      kitty-icon = pkgs.fetchFromGitHub {
        owner = "DinkDonk";
        repo = "kitty-icon";
        rev = "main";
        hash = "sha256-f+uiesvd0Vdoef6X2kqmbd+4CX2TXdkUGwZdzaKg5bY=";
      };
    in
    {
      programs.kitty.extraConfig = ''
        adjust_line_height 100%
        adjust_column_width 100%
        window_padding_width 0 4
      '';
      xdg.configFile."kitty/kitty.app.png" = lib.mkIf config.programs.kitty.enable {
        source = "${kitty-icon}/kitty-dark.png";
      };
    };

  den.aspects.preservation.includes = [
    (
      { user }:
      {
        nixos =
          {
            lib,
            config,
            options,
            ...
          }:
          let
            inherit (user) userName;
            hasHm = options ? home-manager;
          in
          {
            profiles.preservation.users.${userName}.directories =
              lib.optionals (hasHm && config.home-manager.users.${userName}.programs.kitty.enable)
                [
                  ".config/kitty"
                ];
          };
      }
    )
  ];

  den.aspects.desktop.sessions.kde.homeManager = {
    programs.kitty.extraConfig = "# hide_window_decorations yes";
  };
}
