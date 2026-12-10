{
  den.aspects.core.compat.wine.homeManager = { config, ... }: {
    home.sessionVariables.WINEPREFIX = config.xdg.dataHome + "/wine";
  };
}
