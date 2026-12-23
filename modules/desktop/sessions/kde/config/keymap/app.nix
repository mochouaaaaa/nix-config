{

  den.aspects.desktop.sessions.kde.homeManager = {
    programs.plasma = {
      shortcuts = {
        kos-platform = {
          _k_friendly_name = "kos-platform";
          "net.local.kos-clipboard" = "none";
          "net.local.kos-control-center" = "none";
          "net.local.kos-launcher" = "none";
          "net.local.kos-overview" = "Meta+Tab";
          "net.local.kos-show-desktop" = "none";
          "net.local.kos-stage" = "none";
          "net.local.kos-window-switcher" = "none";
        };
        "services/net.local.vicinae.desktop" = {
          _launch = "Meta+Space";
        };
        "services/net.local.vicinae-copy.desktop" = {
          _launch = "Meta+P";
        };
        "services/kitty.desktop" = {
          "_launch" = "Meta+Ctrl+T";
        };
        "services/org.kde.dolphin.desktop" = {
          "_launch" = "Meta+Ctrl+E";
        };
        "services/org.kde.konsole.desktop" = {
          "_launch" = [ ];
        };
        "services/org.kde.kscreen.desktop" = {
          "ShowOSD" = "Display";
        };
        "services/org.kde.plasma-systemmonitor.desktop" = {
          "_launch" = [ ];
        };
        "services/org.kde.plasma.emojier.desktop" = {
          "_launch" = [ ];
        };
        # "services/org.kde.krunner.desktop" = {
        #   "_launch" = ["Search" "Meta+Space"];
        # };
        "services/org.kde.spectacle.desktop" = {
          "ActiveWindowScreenShot" = "none";
          "FullScreenScreenShot" = "none";
          "RecordRegion" = "none";
          # "RectangularRegionScreenShot" = "Meta+Ctrl+A";
          # "WindowUnderCursorScreenShot" = "Meta+Ctrl+S";
          "_launch" = "none";
        };
      };
    };
  };
}
