{
  den.aspects.programs.desktop.office.wps = {
    flatpak-apps = [
      {
        appId = "com.wps.Office";
        origin = "flathub";
        overrides = {
          Context.sockets = [
            "x11"
            "!fallback-x11"
          ];
          Environment = {
            QT_QPA_PLATFORM = "xcb";
            QT_IM_MODULE = "fcitx5";
          };
        };
      }
    ];
    homeManager = _: {
      home.packages = [
        # pkgs.wpsoffice-cn
        # nur.repos.novel2430.wpsoffice-cn
        # nur.repos.rewine.ttf-wps-fonts
        # nur.repos.rewine.ttf-ms-win10
      ];
    };
  };
}
