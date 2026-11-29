{
  den.aspects.desktop-common.nixos = {
    security = {
      polkit.enable = true;

      pam.services = {
        swaylock = { };
        hyprlock = { };
      };
    };
  };
}
