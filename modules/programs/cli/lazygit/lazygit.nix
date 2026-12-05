{
  den.aspects = {
    programs.cli.provides.lazygit.homeManager = {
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
}
