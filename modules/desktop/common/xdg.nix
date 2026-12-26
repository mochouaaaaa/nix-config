{
  den.aspects.desktop.portal.gtk = {
    desktop-window-settings = [
      {
        id = "xdg-desktop-portal-gtk";
        floating = true;
        size = {
          width = 0.7;
          height = 0.7;
        };
      }
    ];

    nixos = { pkgs, ... }: {
      xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
    };

    homeManager =
      {
        lib,
        pkgs,
        ...
      }:
      {
        xdg.portal = {
          enable = lib.mkForce true;
          extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
          config.common = {
            default = [ "gtk" ];
            "org.freedesktop.impl.portal.Secret" = [ "oo7-portal" ];
          };
          xdgOpenUsePortal = true;
        };
      };
  };

  den.aspects.desktop.user.homeManager =
    {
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
      };
    };
}
