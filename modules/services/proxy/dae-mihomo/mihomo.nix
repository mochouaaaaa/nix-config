{
  den.aspects.proxy.provides.dae-mihomo = {

    persist.directories = [ "/var/lib/private/mihomo" ];

    nixos =
      {
        pkgs,
        lib,
        config,
        options,
        ...
      }:
      let
        cfg = config.profiles.services.proxy.mihomo;

        hasSubscription = lib.hasAttrByPath [
          "age"
          "secrets"
          "subscription"
        ] config;

        hasProfilesDNS = lib.hasAttrByPath [
          "profiles"
          "services"
          "dns"
        ] options;
      in
      {
        config = lib.mkMerge (
          [
            (lib.mkIf hasSubscription {
              profiles.services.proxy.mihomo.subscriptionEnvironmentFile =
                lib.mkDefault config.age.secrets.subscription.path;
            })

            (lib.mkIf (cfg.subscriptionEnvironmentFile == null || cfg.subscriptionEnvironmentFile == "") {
              services = {
                mihomo.enable = lib.mkForce false;
                dae.enable = lib.mkForce false;
              };
            })
            (lib.mkMerge [
              {
                environment.systemPackages = [
                  (pkgs.makeDesktopItem {
                    name = "mihomo-webui";
                    desktopName = "Mihomo WebUI";
                    genericName = "Proxy Dashboard";
                    comment = "Launch Mihomo WebUI";
                    exec = ''firefox --new-window "http://127.0.0.1:9090/ui"'';
                    icon = "network-vpn";
                    terminal = false;
                    type = "Application";
                    categories = [
                      "Network"
                      "Monitor"
                    ];
                  })
                ];

                services.mihomo = {
                  enable = true;
                  webui = pkgs.metacubexd;
                  configFile = ./mihomo.yaml;
                  processesInfo = true;
                };

                systemd.services.mihomo-config = {
                  description = "Generate Mihomo configuration";
                  restartTriggers = [
                    config.services.mihomo.configFile
                    (builtins.toJSON {
                      inherit (cfg) address;
                      subscription = cfg.subscriptionEnvironmentFile;
                      httpPort = cfg.http.port;
                      socksPort = cfg.socks.port;
                      dnsPort = cfg.dns.listen;
                    })
                  ];

                  serviceConfig = {
                    Type = "oneshot";
                    RemainAfterExit = true;
                    EnvironmentFile = lib.optional (
                      cfg.subscriptionEnvironmentFile != null
                    ) cfg.subscriptionEnvironmentFile;

                    Environment = [
                      "MIHOMO_HTTP_PORT=${toString cfg.http.port}"
                      "MIHOMO_ALL_ADDRESS=${cfg.address}"
                      "MIHOMO_SOCKS_PORT=${toString cfg.socks.port}"
                      "MIHOMO_DNS_ENABLE=true"
                      "MIHOMO_DNS_LISTEN=${cfg.address}:${toString cfg.dns.listen}"
                      "MIHOMO_DNS_IPV6=${builtins.toJSON cfg.dns.ipv6}"
                    ];

                    RuntimeDirectory = "mihomo-config";
                    RuntimeDirectoryMode = "0700";
                    RuntimeDirectoryPreserve = "yes";

                    ExecStart = pkgs.writeScript "mihomo-config-generator" ''
                      #!${pkgs.python3}/bin/python3
                      import os
                      from pathlib import Path
                      from string import Template

                      template = Path("${config.services.mihomo.configFile}")
                      output = Path("/run/mihomo-config/config.yaml")

                      envs = os.environ
                      content = template.read_text()
                      content = Template(content).safe_substitute(**envs)

                      output.write_text(content)
                      output.chmod(0o600)
                    '';
                  };
                };

                networking.firewall =
                  lib.mkIf
                    (
                      !(lib.elem cfg.address [
                        "127.0.0.1"
                        "::1"
                        "localhost"
                      ])
                    )
                    {
                      allowedTCPPorts = lib.unique [
                        cfg.http.port
                        cfg.socks.port
                      ];

                      allowedUDPPorts = lib.unique [
                        cfg.http.port
                        cfg.socks.port
                      ];
                    };

                systemd.services.mihomo = {
                  requires = [ "mihomo-config.service" ];
                  after = [ "mihomo-config.service" ];
                  restartTriggers = [
                    config.services.mihomo.configFile
                  ];

                  serviceConfig = {
                    LoadCredential = lib.mkForce "config.yaml:/run/mihomo-config/config.yaml";
                    RestrictAddressFamilies = [
                      "AF_UNIX"
                      "AF_NETLINK"
                    ];
                  };
                };
              }

              (lib.mkIf config.services.mihomo.tunMode {
                networking.firewall.checkReversePath = lib.mkDefault "loose";
              })
            ])
          ]
          ++ lib.optional hasProfilesDNS {
            profiles.services.dns = {
              mihomoSocksAddress = "${cfg.address}:${toString cfg.socks.port}";
              mihomoDNSListen = "${cfg.address}:${toString cfg.dns.listen}";
              mihomoEnable = true;
            };
          }
        );
      };
  };

}
