{
  den.aspects.desktop.services.printing.nixos.services.printing.enable = true;

  den.aspects.desktop.base.nixos = {
    services.udev.extraRules = ''
      KERNEL=="uinput", MODE="0660", GROUP="uinput"
    '';
  };
}
