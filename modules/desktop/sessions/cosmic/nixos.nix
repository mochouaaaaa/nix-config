{
  den.aspects = {
    desktop.sessions.cosmic = {

      nixos =
        { pkgs, ... }:
        {
          services.desktopManager.cosmic.enable = true;

          services.displayManager.cosmic-greeter.enable = true;

          environment.cosmic.excludePackages = with pkgs; [
            cosmic-term
            cosmic-store
            cosmic-edit
          ];
        };
    };
  };
}
