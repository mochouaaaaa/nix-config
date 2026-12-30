{
  den.aspects = {
    programs.cli.btop = {

      noctalia-templates = {
        builtin_ids = [ "btop" ];
        homeManager = _: {
          programs.btop.settings = {
            color_theme = "noctalia";
            theme_background = true;
          };
        };
      };

      homeManager = {
        programs.btop.enable = true;
      };
    };
  };
}
