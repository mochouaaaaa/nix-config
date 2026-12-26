{
  den.aspects = {
    programs.cli.lazygit = {
      "noctalia-templates" = {
        community_ids = [ "lazygit" ];
      };

      homeManager = {
        home.shellAliases = {
          lg = "lazygit";
          lg-gemini = "LAZYGIT_COMMIT_PROVIDER=gemini lazygit";
          lg-openai = "LAZYGIT_COMMIT_PROVIDER=openai lazygit";
        };

        programs.lazygit = {
          enable = true;
          shellWrapperName = "lazygit";
        };
      };
    };
  };
}
