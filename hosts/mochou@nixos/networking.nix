{ den, ... }:
{
  includes = [ den.aspects.host.networking.iwd-networkd ];

  nixos = { pkgs, ... }: {
    networking = {
      bridges.br0.interfaces = [ "enp6s0" ];
      interfaces = {
        enp6s0.useDHCP = false;
        br0.useDHCP = true;
      };
    };

    systemd.network.networks."40-wifi" = {
      # iwd can recreate the station interface with a different name.
      matchConfig = {
        PermanentMACAddress = "a4:f9:33:0a:67:a2";
        WLANInterfaceType = "station";
      };
      DHCP = "no";
      address = [ "192.168.1.20/24" ];
      routes = [
        {
          Gateway = "192.168.1.1";
          Metric = 2048;
        }
      ];
      dns = [ "192.168.1.1" ];
      networkConfig.IPv6AcceptRA = true;
    };

    systemd.services.iwd.preStart =
      let
        # Plaintext test profile. iwd reads it from its state directory.
        wifiProfile = pkgs.writeText "CMCC-3QZ6-5G.psk" ''
          [Settings]
          AutoConnect=true

          [Security]
          Passphrase=5cedyz5h
        '';
      in
      ''
        install -d -m 0700 /var/lib/iwd
        install -m 0600 ${wifiProfile} /var/lib/iwd/CMCC-3QZ6-5G.psk
      '';
  };
}
