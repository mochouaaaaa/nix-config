{
  den.aspects.desktop.user.homeManager =
    {
      lib,
      config,
      pkgs,
      ...
    }:
    {
      home = {
        packages = with pkgs; [
          xdg-utils
          xdg-user-dirs
        ];
        shellAliases.open = "xdg-open";
      };

      xdg = {
        userDirs = {
          enable = true;
          createDirectories = true;
          setSessionVariables = true;
          extraConfig.SCREENSHOTS = "${config.xdg.userDirs.pictures}/Screenshots";
        };

        mimeApps.enable = true;

        portal = {
          enable = lib.mkForce true;
          extraPortals = [ pkgs.xdg-desktop-portal-gtk ];

          config = {
            common = {
              default = [ "gtk" ];
              "org.freedesktop.impl.portal.Secret" = [ "gnome-keyring" ];
            };
          };

          xdgOpenUsePortal = true;
        };
      };
    };
}
