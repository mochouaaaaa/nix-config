{ den, ... }:
{
  den.aspects = {
    programs.desktop.email.evolution = {
      includes = [ den.aspects.programs.desktop.email.evolution-system ];
      homeManager.xdg.mimeApps.defaultApplications."x-scheme-handler/mailto" =
        "org.gnome.Evolution.desktop";
      persistHome.directories = [
        ".config/evolution"
        ".local/share/evolution"
        ".cache/evolution"
      ];
    };

    programs.desktop.email.evolution-system.nixos =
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

  };
}
