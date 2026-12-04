{
  den.aspects = {
    programs.cli.provides.nh.homeManager = {
      programs.nh = {
        enable = true;
        clean = {
          enable = true;
          dates = "weekly";
          extraArgs = "--keep-since 7d --keep 5";
        };
      };
    };
  };
}
