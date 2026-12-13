{
  den.aspects.core.compat.wine = {
    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = [ pkgs.wineWow64Packages.stable ];
      };

    homeManager =
      { config, ... }:
      {
        home.sessionVariables.WINEPREFIX = config.xdg.dataHome + "/wine";
      };
  };
}
