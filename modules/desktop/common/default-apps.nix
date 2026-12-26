_: {
  den.aspects = {
    desktop.default-apps = {
      desktop-window-settings = [
        {
          id = [
            "file-roller"
            "org.gnome.FileRoller"
          ];
          floating = true;
          size = {
            width = 0.6;
            height = 0.7;
          };
        }
        {
          id = [
            "evince"
            "org.gnome.Evince"
          ];
          floating = true;
          size = {
            width = 0.7;
            height = 0.7;
          };
        }
      ];

      homeManager =
        { pkgs, ... }:
        let
          documentViewers = [ pkgs.evince ];
          archiveManagers = [ pkgs.file-roller ];
        in
        {
          home.packages = documentViewers ++ archiveManagers;

          xdg.mimeApps = {
            # Use explicit desktop-file IDs so desktop environments do not have
            # to guess between every application that advertises a MIME type.
            defaultApplications = {
              # Documents and images
              "application/pdf" = "org.gnome.Evince.desktop";

              # Archives
              "application/zip" = "org.gnome.FileRoller.desktop";
              "application/x-7z-compressed" = "org.gnome.FileRoller.desktop";
              "application/x-tar" = "org.gnome.FileRoller.desktop";
              "application/x-compressed-tar" = "org.gnome.FileRoller.desktop";
              "application/x-bzip-compressed-tar" = "org.gnome.FileRoller.desktop";
              "application/x-xz-compressed-tar" = "org.gnome.FileRoller.desktop";
              "application/gzip" = "org.gnome.FileRoller.desktop";
              "application/x-bzip" = "org.gnome.FileRoller.desktop";
              "application/x-xz" = "org.gnome.FileRoller.desktop";
              "application/x-rar" = "org.gnome.FileRoller.desktop";
              "application/vnd.rar" = "org.gnome.FileRoller.desktop";
            };

            # Keep the package-derived associations as fallbacks. Program modules
            # contribute Firefox, Thunderbird, MPV and imv to this list.
            defaultApplicationPackages = documentViewers ++ archiveManagers;
          };
        };
    };
  };
}
