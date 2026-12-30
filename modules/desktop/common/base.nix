{
  den.aspects.desktop.base.nixos = {
    xdg.portal = {
      enable = true;
      xdgOpenUsePortal = true;
    };
  };

  den.aspects.desktop.services.geoclue.nixos.services.geoclue2.enable = true;
}
