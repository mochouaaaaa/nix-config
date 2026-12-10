{
  den.aspects = {
    desktop.sessions.cosmic = {

      nixos =
        { pkgs, ... }:
        {
          services.desktopManager.cosmic.enable = true;

          environment.cosmic.excludePackages = with pkgs; [
            cosmic-term
            cosmic-store
            cosmic-edit
          ];
        };
    };
  };
}
