{
  den.aspects.desktop.base.nixos = {
    security = {
      polkit.enable = true;
      pam.services = {
        swaylock = { };
        hyprlock = { };
      };
    };
  };
}
