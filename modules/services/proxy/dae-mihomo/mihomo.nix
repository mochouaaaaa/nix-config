{ inputs, ... }: {
  den.aspects.services.proxy.dae-mihomo = {
    vicinae-extensions = {
      name = "vicinae-clash";
      author = "xiaozhuai";
    };

    persist.directories = [ "/var/lib/private/mihomo" ];
    persistHome.directories = [ ".local/state/sub-store" ];

    sopsNixos.module.sops.secrets.subscription = { };

    homeManager = {
      imports = [ inputs.mochou_nur.homeModules.sub-store ];
      services.sub-store = {
        enable = true;
      };

    };

    nixos =
      {
        pkgs,
        lib,
        config,
        host,
        ...
      }:
      let
        cfg = config.profiles.services.proxy.mihomo;
        subStore = config.home-manager.users.${host.primaryUser}.services.sub-store or { };
        subStoreHost = subStore.host or "127.0.0.1";
        subStoreAddress = if lib.hasInfix ":" subStoreHost then "[${subStoreHost}]" else subStoreHost;
        subStorePort = toString (subStore.port or 3000);
        defaultSubscription = "http://${subStoreAddress}:${subStorePort}/download/collection/all?target=ClashMeta&prettyYaml=true&noFlow=true";
      in
      {
        config = lib.mkMerge [
          {
            profiles.services.dns = {
              mihomoSocksAddress = "${cfg.address}:${toString cfg.socks.port}";
              mihomoDNSListen = "${cfg.address}:${toString cfg.dns.listen}";
              mihomoEnable = true;
            };
          }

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
                partOf = [ "mihomo.service" ];
                restartTriggers = [
                  config.services.mihomo.configFile
                  (builtins.toJSON {
                    inherit (cfg) address;
                    httpPort = cfg.http.port;
                    socksPort = cfg.socks.port;
                    dnsPort = cfg.dns.listen;
                  })
                ];

                serviceConfig = {
                  Type = "oneshot";
                  RemainAfterExit = true;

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

                    envs = dict(os.environ)
                    default_subscription = ${builtins.toJSON defaultSubscription}
                    envs["SUBSCRIPTION"] = os.getenv("SUBSCRIPTION", default_subscription)
                    if not envs["SUBSCRIPTION"]:
                        raise SystemExit("Empty Mihomo SUBSCRIPTION")

                    content = template.read_text()
                    content = Template(content).substitute(**envs)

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
                  defaultSubscription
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
        ];
      };
  };

}
