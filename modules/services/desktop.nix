{
  den.aspects.desktop.base.nixos = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [ ddcutil ];
    services.ddccontrol.enable = true;
  };
}
