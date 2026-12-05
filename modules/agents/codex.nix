{
  den.aspects = {
    agents.provides = {
      codex = {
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
