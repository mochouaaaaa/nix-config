{ den, ... }: {
  den.aspects.binary-caches.noctalia.nix-caches = {
    url = "https://noctalia.cachix.org";
    publicKey = "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4=";
  };

  den.aspects.desktop.shell.noctalia = {
    includes = [ den.aspects.binary-caches.noctalia ];
    desktop-window-settings = [
      {
        id = "dev.noctalia.Noctalia";
        floating = true;
        size = {
          width = 1080;
          height = 920;
        };
      }
    ];

    homeManager = { config, lib, ... }: {
      # UWSM keeps XDG_SESSION_ID out of the systemd user manager's environment.
      systemd.user.services.noctalia.Service = lib.mkIf config.programs.noctalia.systemd.enable {
        EnvironmentFile = "-%t/uwsm/env_session.conf";
      };

      services.blueman-applet.enable = lib.mkForce false;
      services.network-manager-applet.enable = lib.mkForce false;

      programs.noctalia = {
        enable = true;
        systemd.enable = true;
        settings = {
          widget.tray.icon_override_blacklist = [ "Fcitx" ];
          desktop_widgets = {
            enabled = false;
          };
          control_center = {
            sidebar = "full";
            sidebar_section = "full";
            calendar = {
              hide_past_events = true;
              show_events_location = true;
              show_week_numbers = true;
            };
          };
          accessibility = {
            high_contrast = false;
            ui_scale = 1.0;
          };
          audio = {
            enable_overdrive = false;
            enable_sounds = false;
            sound_volume = 0.5;
            colorize_icons = true;
          };
          location = {
            address = "北京";
            auto_locate = false;
            custom_schedule = false;
            longitude = 39.9042;
            sunrise = "";
            sunset = "";
          };
          calendar = {
            dedupe_events = true;
            enabled = true;
            account.calendar_icloud = {
              type = "vdir";
            };
          };
        };
      };
    };

    persistHome.directories = [
      # ".cache/noctalia"
      ".local/state/noctalia/chromium-based"
      ".local/state/noctalia/clipboard"
      ".local/state/noctalia/community-palettes"
      ".local/state/noctalia/community-templates"
      ".local/state/noctalia/notification_history_assets"
      ".local/state/noctalia/plugin-cache"
      ".local/state/noctalia/plugins"
    ];

  };

}
