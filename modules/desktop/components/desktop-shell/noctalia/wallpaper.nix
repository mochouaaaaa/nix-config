{
  den.aspects.desktop-shell.provides.noctalia.homeManager = { config, ... }: {
    programs.noctalia = {
      settings = {
        wallpaper = {
          directory = "${config.home.homeDirectory}/Pictures/Wallpapers";
          directory_dark = "";
          directory_light = "";
          edge_smoothness = 0.30000001192092896;
          enabled = true;
          fill_color = "";
          fill_mode = "fit";
          per_monitor_directories = false;
          transition = [
            "diamond"
            "disc"
            "fade"
            "golden"
            "honeycomb"
            "melt"
            "pixel"
            "stripes"
            "vortex"
            "wipe"
            "zoom"
          ];
          transition_duration = 1500.0;
          transition_on_startup = false;

          automation = {
            enabled = false;
            interval_seconds = 1800;
            order = "random";
            recursive = true;
          };
        };
      };
    };
  };
}
