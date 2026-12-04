{
  nixos =
    {
      config,
      host,
      lib,
      ...
    }:
    {

      networking = {
        # desktop need its cli for status bar
        networkmanager = {
          enable = true;
          ensureProfiles = {
            environmentFiles = lib.optional (
              host.settings.agenix.secrets.nixos ? home_wifi_pwd
            ) config.age.secrets.home_wifi_pwd.path;
            profiles = {
              home-wifi = {
                connection = {
                  type = "wifi";
                  id = "TP-LINK-TEST";
                  permissions = "";
                };
                wifi = {
                  ssid = "TP-LINK-TEST";
                  mode = "infrastructure";
                };
                wifi-security = {
                  auth-alg = "open";
                  key-mgmt = "wpa-psk";
                  psk = "$HOME_WIFI_PASSWORD";
                };

                ipv4.method = "auto";
                ipv6.method = "auto";
              };
              wifi-backup = {
                connection = {
                  id = "CMCC-3QZ6-5G";
                  type = "wifi";
                  autoconnect = true;
                  autoconnect-priority = 50;
                  autoconnect-retries = 0;
                };
                wifi = {
                  mode = "infrastructure";
                  ssid = "CMCC-3QZ6-5G";
                };
                wifi-security = {
                  auth-alg = "open";
                  key-mgmt = "wpa-psk";
                  psk = "5cedyz5h";
                };

                ipv4.method = "auto";
                ipv6.method = "auto";
              };
            };
          };
        };
        useDHCP = lib.mkForce false;
        dhcpcd.enable = false;

        interfaces.enp6s0.useDHCP = lib.mkForce true;
        interfaces.wlp5s0.useDHCP = lib.mkForce true;

        bridges.br0.interfaces = [
          "enp6s0"
        ];
        interfaces.br0.useDHCP = true;

      };

    };
}
