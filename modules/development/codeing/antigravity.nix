{
  # Antigravity CLI is an AI coding agent; delegate installation and configuration
  # to Home Manager's native program module.
  den.aspects = {
    development.codeing.antigravity = {
      noctalia-templates = {
        community_ids = [ "antigravity" ];
      };
      persistHome.directories = [ ".antigravity-ide" ];

      hmLinux = _: {
        # home.packages = [ pkgs.antigravity-hub ];
        programs = {
          # antigravity-ide = {
          #   enable = true;
          #   mutableExtensionsDir = true;
          # };
          antigravity-cli = {
            enable = true;
            mutableSettings = true;
          };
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
