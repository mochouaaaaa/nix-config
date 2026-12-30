{
  den.aspects.programs.terminals.kitty.desktop-window-settings = [
    {
      hyprland.launch = {
        workspace = 1;
        command = "kitty";
      };
    }
  ];

  den.aspects.programs.terminals.kitty.hmLinux =
    {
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
      xdg = {
        configFile."kitty/kitty.app.png" = {
          source = "${kitty-icon}/kitty-dark.png";
        };
        dataFile."applications/kitty.desktop" = {
          text = builtins.replaceStrings [ "Icon=kitty" ] [ "Icon=${kitty-icon}/kitty-dark.png" ] (
            builtins.readFile "${config.programs.kitty.package}/share/applications/kitty.desktop"
          );
        };

      };
    };

}
