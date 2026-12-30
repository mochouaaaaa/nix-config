{
  den.aspects.desktop.services.ddc.nixos = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [ ddcutil ];
    services.ddccontrol.enable = true;
  };
}
