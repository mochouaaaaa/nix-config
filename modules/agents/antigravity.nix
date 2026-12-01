{ den, ... }: {
  # Antigravity CLI is an AI coding agent; delegate installation and configuration
  # to Home Manager's native program module.
  den.aspects = {
    agents.provides.antigravity = {
      includes = [ den.aspects.hm-platforms ];

      persistHome.directories = [ ".antigravity-ide" ];

      hmLinux = {
        programs.antigravity-cli = {
          enable = true;
          mutableSettings = true;
        };
      };

      homeManager = {
        programs = {
          # antigravity-ide = {
          #   enable = true;
          # };

        };
      };
    };
  };

}
