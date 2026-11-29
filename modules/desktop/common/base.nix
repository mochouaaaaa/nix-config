{
  den.aspects.desktop.base = {
    nixos = { pkgs, ... }: {
      services.geoclue2.enable = true;
      environment.systemPackages = [ pkgs.uwsm ];
      xdg.portal = {
        enable = true;
        extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
      };
    };
  };
}
