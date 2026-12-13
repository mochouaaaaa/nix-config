{
  den.aspects.programs.desktop.email.evolution = {

    homeManager.xdg.mimeApps.defaultApplications."x-scheme-handler/mailto" =
      "org.gnome.Evolution.desktop";

    nixos =
      {
        pkgs,
        ...
      }:
      {
        programs.evolution = {
          enable = true;
          plugins = [ pkgs.evolution-ews ];
        };
      };

    persistHome.directories = [
      ".config/evolution"
      ".local/share/evolution"
      ".cache/evolution"
    ];

  };
}
