{ den, ... }: {
  den.aspects = {
    agents.provides = {
      codex = {
        includes = [ den.aspects.hm-platforms ];

        persistHome.directories = [ ".config/codex" ];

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
  };

}
