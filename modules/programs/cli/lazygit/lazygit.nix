{
  den.aspects = {
    programs.cli.provides.lazygit.homeManager = {
      programs.lazygit = {
        enable = true;
        shellWrapperName = "lazygit";
      };
    };
  };
}
