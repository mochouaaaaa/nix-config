{
  den.aspects.host.networking.iwd-networkd.nixos = { config, lib, ... }: {
    networking = {
      networkmanager.enable = false;
      wireless = {
        enable = false;
        iwd = {
          enable = true;
          settings.General.EnableNetworkConfiguration = false;
        };
      };
      dhcpcd.enable = false;
      useNetworkd = true;
      useDHCP = lib.mkDefault true;
    };

    services.resolved.enable = true;
    systemd.network.wait-online.anyInterface = lib.mkDefault true;

    # A resolvconf file in the writable /etc layer can hide the resolved symlink.
    systemd.tmpfiles.rules = lib.optional config.system.etc.overlay.enable "L+ /etc/resolv.conf - - - - ${
      config.environment.etc."resolv.conf".source
    }";
  };
}
