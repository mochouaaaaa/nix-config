{
  den.aspects.desktop.shell.noctalia.homeManager = {
    programs.noctalia = {

      settings = {
        shell = {
          clipboard_enabled = true;
          clipboard_keep_from_closed_apps = false;
          polkit_agent = true;
          password_style = "random";
          polkit_colorize_icons = true;
          popup_shadows = false;
          settings_expand_all_groups = true;
          settings_window_translucent = true;
          shadow = {
            alpha = 0.65;
          };
          screenshot = {
            confirm_region = true;
            remember_last_region = true;
            copy_on_close = true;
            freeze_screen = true;
            annotate = true;
            save_to_file = true;
            copy_to_clipboard = true;
            show_cursor = true;
            region_border_width = 2.0;
            region_dim_opacity = 0.72;
            show_region_hint = true;
            show_region_dimensions = true;
            region_modifier = "super";
          };
          panel = {
            transparency_mode = "glass";
          };
          greeter_sync = {
            auto_sync = false;
          };
        };
      };

    };
  };
}
