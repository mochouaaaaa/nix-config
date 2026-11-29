_:

{
  den.aspects = {
    darwin = {
      homeManager = _: { };
    };

    linux = {
      homeManager =
        { config, ... }:
        let
          d = config.xdg.dataHome;
        in
        {
          home.sessionVariables.WINEPREFIX = d + "/wine";
        };
    };

    session-variables.generic =
      { config, ... }:
      let
        c = config.xdg.configHome;
        cache = config.xdg.cacheHome;
      in
      {
        home.sessionVariables = {
          LESSHISTFILE = cache + "/less/history";
          LESSKEY = c + "/less/lesskey";
          DELTA_PAGER = "less -R";
        };
      };
  };
}
