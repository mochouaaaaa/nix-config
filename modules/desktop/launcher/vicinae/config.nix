{
  den.aspects.desktop.launcher.vicinae = {
    desktop-window-settings = [
      {
        id = "vicinae";
        floating = true;
        hyprland.effects.rounding = 8;
      }
    ];

    noctalia-templates = {
      community_ids = [ "vicinae" ];
      homeManager = { lib, ... }: {
        programs.vicinae.settings = {
          theme = {
            light.name = lib.mkForce "noctalia";
            dark.name = lib.mkForce "noctalia";
          };
          launcher_window.opacity = lib.mkForce 0.68;
        };
      };
    };

    homeManager =
      { config, ... }:
      let
        defaultFont = config.profiles.fonts.default or "Monaco Nerd Font";
      in
      {
        programs.vicinae = {
          enable = true;
          systemd = {
            enable = true;
            autoStart = true;
          };
          mutableSettings = true;
          settings = {
            close_on_focus_loss = true;
            consider_preedit = true;
            pop_to_root_on_close = true;
            activate_on_single_click = true;
            encrypt_sensitive_data = true;
            favicon_service = "twenty";
            search_files_in_root = true;
            escape_key_behavior = "escape_key_behavior";
            global_shortcuts = {
              toggle = "";
            };
            input_server = {
              enabled = true;
            };
            tray = {
              enabled = true;
            };
            font = {
              rendering = "native";
              normal = {
                size = 12;
                family = defaultFont;
              };
            };
            providers = {
              applications = {
                preferences = {
                  defaultAction = "focus";
                  paths = [ ];
                };
              };
              core = {
                entrypoints = {
                  oauth-token-store = {
                    alias = "oauth";
                    enabled = true;
                  };
                };
              };
              clipboard = {
                entrypoints = {
                  history = {
                    shortcut = "";
                  };
                };
              };
            };
            launcher_window = {
              opacity = 0.78;
              client_side_decorations = {
                enabled = true;
                rounding = 10;
                border_width = 0;
                shadow_size = 10;
              };
              layer_shell.enabled = true;
              floating_status_bar = true;
            };
          };
        };
      };

    persistHome.directories = [
      ".local/state/vicinae"
      ".local/share/vicinae"
    ];

  };

}
