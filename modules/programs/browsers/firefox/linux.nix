{
  den.aspects.programs.browsers.firefox = {
    vicinae-extensions = { config, ... }: {
      name = "firefox";
      author = "knoopx";
      settings.preferences.profile_dir = config.programs.firefox.configPath;
    };

    desktop-window-settings = [
      {
        hyprland.launch = {
          workspace = 2;
          command = "firefox";
        };
      }
      {
        id = "firefox";
        workspace = 2;
        niri.effects.opacity = 0.85;
      }
      {
        id = "firefox";
        title = "我的足迹";
        floating = true;
        size = {
          width = 1180;
          height = 730;
        };
      }
      {
        id = "firefox";
        title = "画中画";
        floating = true;
      }
    ];

    persistHome.directories = [
      ".mozilla"
      ".config/mozilla"
      ".cache/mozilla"
    ];

    hmLinux =
      {
        pkgs,
        user,
        config,
        ...
      }:
      {
        services.psd.enable = false;

        programs.firefox = {
          package = pkgs.firefox-bin;
          configPath = "${config.xdg.configHome}/mozilla/firefox";

          profiles.${user.userName} = {
            settings = {
              # "ui.key.menuAccessKey" = 0;
              #
              # "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
              # "browser.uidensity" = 0;
              # "layers.acceleration.force-enabled" = true;
              # "mozilla.widget.use-argb-visuals" = true;
              # "widget.gtk.rounded-bottom-corners.enabled" = true;
              # "widget.gtk.non-native-titlebar-buttons.enabled" = false;
              # "svg.context-properties.content.enabled" = true;
              #
              # "gnomeTheme.hideSingleTab" = true;
            };
          };

        };
        xdg.mimeApps = {
          defaultApplicationPackages = [ config.programs.firefox.package ];
          defaultApplications = {
            "text/html" = "firefox.desktop";
            "application/xhtml+xml" = "firefox.desktop";
            "x-scheme-handler/http" = "firefox.desktop";
            "x-scheme-handler/https" = "firefox.desktop";
            "x-scheme-handler/ftp" = "firefox.desktop";
          };
        };
      };

  };

}
