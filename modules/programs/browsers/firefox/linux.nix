{
  den.aspects.browsers.provides.firefox.includes = [
    ({ user }: {
      homeManager =
        {
          lib,
          config,
          pkgs,

          ...
        }:
        {
          services.psd.enable = false;

          programs.firefox = {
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
          }
          // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
            package = pkgs.firefox-bin;
            configPath = "${config.xdg.configHome}/mozilla/firefox";
          };

          xdg.mimeApps = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
            defaultApplicationPackages = [ config.programs.firefox.package ];
          };

        };
    })
  ];

  den.aspects.preservation.includes = [
    ({ user }: {
      nixos =
        {
          lib,
          config,
          ...
        }:
        {
          profiles.preservation.users.${user.userName}.directories =
            lib.optionals config.home-manager.users.${user.userName}.programs.firefox.enable
              [
                ".mozilla"
                ".config/mozilla"
                ".cache/mozilla"
              ];
        };
    })
  ];

}
