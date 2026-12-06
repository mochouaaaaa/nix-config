{

  den.aspects.desktop-shell.provides.noctalia.homeManager = {
    programs.noctalia = {
      settings = {
        widget = {
          workspaces = {
            show_icons = true;
            hide_when_empty = true;
          };
          taskbar = {
            group_by_workspace = true;
            hide_empty_workspaces = true;
            show_running = true;
            show_workspace_label = true;
            workspace_group_capsule = true;
            workspace_group_content = "icons";
          };
          clock = {
            font_family = "Maple Mono CN";
            font_weight = 200;
            format = "{:%-m月%-d日 周%a %H:%M}";
          };
          media = {
            hide_when_idle = true;
            hide_when_no_media = true;
          };
          privacy = {
            hide_inactive = true;
          };
        };
        bar = {
          order = [ "taskbar" ]; # "widgets"
          widgets = {
            concave_edge_corners = false;
            font_family = "Maple Mono CN";
            font_weight = 400;
            margin_ends = 0;
            padding = 30;
            panel_overlap = 0;
            radius = 18;
            radius_top_left = 0;
            radius_top_right = 0;
            scale = 1.1500000096857548;
            shadow = false;
            start = [ "taskbar" ];
            widget_spacing = 16;
            center = [
              "media"
              "privacy"
            ];
            end = [
              "tray"
              "notifications"
              "network"
              "bluetooth"
              "control-center"
              "clock"
              "session"
            ];
          };
        };
      };
    };
  };
}
