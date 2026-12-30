{
  den.aspects = {
    programs.cli.fd.homeManager = {
      programs.fd = {
        enable = true;
        ignores = [
          ".git/"
          "*.bak"
          ".backup/"
        ];
      };
    };
  };
}
