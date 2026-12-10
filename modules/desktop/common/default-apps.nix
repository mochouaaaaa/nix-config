{ den, ... }:
let
  whenAspect = aspect: den.lib.policy.when ({ hasAspect, ... }: hasAspect aspect);
in
{
  den.aspects = {
    desktop.default-apps = {
      includes = [
        (whenAspect den.aspects.desktop.nautilus {
          homeManager.xdg.mimeApps.defaultApplications."inode/directory" = "org.gnome.Nautilus.desktop";
        })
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
