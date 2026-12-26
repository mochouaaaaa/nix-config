{
  den.aspects.desktop.services.xserver.nixos = { pkgs, ... }: {
    services.xserver = {
      enable = true;
      excludePackages = with pkgs; [
        xterm
      ];
    };
  };
}
