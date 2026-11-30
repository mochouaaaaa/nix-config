{ den, ... }: {
  den.aspects = {
    agents.provides.codex = {
      includes = [ den.aspects.hm-platforms ];
      hmLinux = {
        programs.codex = {
          enable = true;
          mutableSettings = true;
        };
      };
      hmDarwin = {
        programs.codex.enable = true;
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
