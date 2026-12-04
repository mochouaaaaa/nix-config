{ den, ... }:
{
  den.aspects = {
    programs.desktop.email.provides.evolution = {
      includes = [ den.aspects.programs.desktop.email.provides.evolution-system ];
      nixos = _: { };
      persistHome.directories = [
        ".config/evolution"
        ".local/share/evolution"
        ".cache/evolution"
      ];
    };

    programs.desktop.email.provides.evolution-system.nixos =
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
