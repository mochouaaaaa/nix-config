{
  den.aspects.linux.homeManager = { config, ... }: {
    home.sessionVariables.WINEPREFIX = config.xdg.dataHome + "/wine";
  };
}
