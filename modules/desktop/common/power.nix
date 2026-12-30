{
  den.aspects.desktop.services.sysprof.nixos.services.sysprof.enable = true;

  den.aspects.desktop.services.power.nixos = {
    services = {
      power-profiles-daemon.enable = true;
      upower.enable = true;
    };
  };
}
