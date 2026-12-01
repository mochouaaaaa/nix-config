{ den, ... }:
{
  den.aspects = {
    email.provides.evolution = {
      includes = [ den.aspects."programs.evolution" ];
      nixos = _: { };
      persistHome.directories = [
        ".config/evolution"
        ".local/share/evolution"
        ".cache/evolution"
      ];
    };

    "programs.evolution".nixos =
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
