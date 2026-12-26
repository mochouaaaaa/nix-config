{
  den.aspects.desktop.sessions.hyprland.homeManager =
    { lib, pkgs, ... }:
    let
      picker = pkgs.hyprland-preview-share-picker;
      regionCommand = lib.escapeShellArgs [
        (lib.getExe pkgs.slurp)
        "-d"
        "-b"
        "#11111bcc"
        "-c"
        "#89b4fa"
        "-s"
        "#89b4fa26"
        "-f"
        "%o@%X,%Y,%W,%H"
      ];
    in
    {
      home.packages = [ picker ];
      wayland.windowManager.hyprland.settings.window_rule = [
        {
          match.class = "^hyprland-share-picker$";
          float = true;
        }
      ];

      xdg.configFile = {
        "hypr/xdph.conf".text = ''
          screencopy {
            custom_picker_binary = ${lib.getExe picker}
          }
        '';
        "hyprland-preview-share-picker/config.yaml".source =
          (pkgs.formats.yaml { }).generate "share-picker.yaml"
            {
              stylesheets = [ "style.css" ];
              default_page = "windows";
              window = {
                width = 1000;
                height = 560;
              };
              image = {
                resize_size = 320;
                widget_size = 180;
              };
              windows.max_per_row = 4;
              outputs.show_label = true;
              region.command = regionCommand;
            };
        "hyprland-preview-share-picker/style.css".source = ./share-picker.css;
      };
    };
}
