{ den, ... }: {
  # Antigravity CLI is an AI coding agent; delegate installation and configuration
  # to Home Manager's native program module.
  den.aspects = {
    agents.provides.antigravity = {
      includes = [ den.aspects.hm-platforms ];

      hmLinux = {
        programs.antigravity-cli = {
          mutableSettings = true;
        };
      };

      homeManager = {
        programs = {
          # antigravity-ide = {
          #   enable = true;
          # };
          antigravity-cli = {
            enable = true;
          };
        };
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
            lib.optional config.home-manager.users.${user.userName}.programs.antigravity-cli.enable
              ".antigravity-ide";
        };
    })
  ];

}
