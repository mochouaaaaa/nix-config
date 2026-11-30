{
  den.aspects = {
    agents.provides.codex.homeManager = { lib, pkgs, ... }: {
      programs.codex = {
        enable = true;
      }
      // lib.optionalAttrs (!pkgs.stdenv.hostPlatform.isDarwin) {
        mutableSettings = true;
      };
    };
  };

  den.aspects.preservation.includes = [
    ({ user }: {
      nixos =
        {
          lib,
          config,
          ...
        }:
        {
          profiles.preservation.users.${user.userName}.directories =
            lib.optional config.home-manager.users.${user.userName}.programs.codex.enable
              ".config/codex";
        };
    })
  ];
}
