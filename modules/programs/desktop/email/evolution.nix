{ den, ... }:
{
  den.aspects = {
    email.provides.evolution = {
      includes = [ den.aspects."programs.evolution" ];
      nixos = _: { };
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

    preservation.includes = [
      ({ user }: {
        nixos =
          {
            lib,
            config,
            ...
          }:
          {
            profiles.preservation.users.${user.userName}.directories =
              lib.optionals config.programs.evolution.enable
                [
                  ".config/evolution"
                  ".local/share/evolution"
                  ".cache/evolution"
                ];
          };
      })
    ];
  };
}
