_: {
  den.default.nixos =
    {
      lib,
      pkgs,
      config,
      ...
    }:
    let
      formatYaml = pkgs.formats.yaml { };
      cfg = config.profiles.services.dns.mosdns;
      cfgDNS = config.profiles.services.dns;
    in
    {
      options.profiles.services.dns.mosdns = {
        webapi = lib.mkOption {
          type = lib.types.str;
          default = "127.0.0.1:8338";
        };

        settings = lib.mkOption {
          default = { };
          description = "Structured plugin lists for mosdns.";
          type = lib.types.submodule {
            freeformType = formatYaml.type;

            options =
              let
                mkPluginListOption =
                  description:
                  lib.mkOption {
                    type = with lib.types; listOf attrs;
                    default = [ ];
                    inherit description;
                  };
              in
              {
                rules = mkPluginListOption "DNS matching and routing rules.";
                upstreams = mkPluginListOption "Upstream DNS servers and forwarding targets.";
                cache-ecs = mkPluginListOption "Cache and EDNS Client Subnet (ECS) plugins.";
                fallback = mkPluginListOption "Fallback plugins.";
                sequences = mkPluginListOption "Named execution sequences.";
                query = mkPluginListOption "Query-stage processing plugins.";
                filters = mkPluginListOption "Domain, IP, or query/response filter plugins.";
                response = mkPluginListOption "Response-stage processing plugins.";
                pre_sequence = mkPluginListOption "Pre-sequence processing plugins.";

                plugins = lib.mkOption {
                  type = with lib.types; listOf attrs;
                  default = lib.concatLists [
                    cfg.settings.rules
                    cfg.settings.upstreams
                    cfg.settings.cache-ecs
                    cfg.settings.fallback
                    cfg.settings.sequences
                    cfg.settings.query
                    cfg.settings.filters
                    cfg.settings.response
                    cfg.settings.pre_sequence
                    [
                      {
                        type = "udp_server";
                        args = {
                          entry = "sequence";
                          inherit (cfgDNS) listen;
                        };
                      }
                      {
                        type = "tcp_server";
                        args = {
                          entry = "sequence";
                          inherit (cfgDNS) listen;
                        };
                      }
                    ]
                  ];
                  readOnly = true;
                  description = "Effective DNS listen address.";
                };
              };
          };
        };
      };
    };

  den.aspects = {
    services.dns.provides.mosdns = {
      nixos =
        {
          lib,
          pkgs,
          config,
          ...
        }:
        let
          formatYaml = pkgs.formats.yaml { };

          cfg = config.profiles.services.dns.mosdns;
          usesMihomo =
            config.profiles.services.dns.mihomoEnable
            && config.services.mihomo.enable
            && config.profiles.services.proxy.mihomo.subscriptionEnvironmentFile != null;
          subscriptionFile = config.profiles.services.proxy.mihomo.subscriptionEnvironmentFile;
          subscriptionCondition =
            if subscriptionFile != null && subscriptionFile != "" then
              subscriptionFile
            else
              "/run/agenix/subscription";
          hasEnvironmentFile = cfg.environmentFile != null && cfg.environmentFile != "";
        in
        {
          config =
            let
              mosdnsSettings = {
                # api = {
                #   http = "${cfg.webapi}";
                # };
                log = {
                  level = "warn";
                  production = false;
                };
                plugins = cfg.settings.plugins;
              };
            in
            {
              profiles.services.dns.mosdns.enable = true;
              networking.firewall.allowedTCPPorts = [ 8335 ];

              services.resolved.settings.Resolve = lib.mkIf config.services.resolved.enable {
                DNS = [ config.profiles.services.dns.listen ];
                # Prefer MosDNS over DNS servers from ordinary default-route links.
                Domains = [ "~." ];
              };

              systemd.services.mosdns =
                let
                  modsndYaml = formatYaml.generate "mosdns.yaml" mosdnsSettings;

                  args = lib.concatStringsSep " " [
                    "-d /var/lib/mosdns/"
                    "-c /var/lib/mosdns/config.yaml"
                  ];
                in
                {
                  enable = true;
                  description = "mosdns: Network-level blocker";
                  unitConfig = {
                    StartLimitIntervalSec = 5;
                    StartLimitBurst = 10;
                    ConditionPathExists =
                      lib.optional hasEnvironmentFile cfg.environmentFile
                      ++ lib.optional usesMihomo subscriptionCondition;
                  };

                  preStart = "${pkgs.writeScript "config-generator" ''
                    #!${pkgs.python3}/bin/python3
                    import os
                    from pathlib import Path
                    from string import Template

                    envs = os.environ
                    required = ("DNS_ID", "DNS_V41", "DNS_V61", "DNS_V42") if ${
                      if hasEnvironmentFile then "True" else "False"
                    } else ()
                    missing = [key for key in required if not envs.get(key)]
                    if missing:
                        raise SystemExit("Missing MosDNS secret variables: " + ", ".join(missing))

                    state_dir = envs.get("STATE_DIRECTORY")
                    if not state_dir:
                        raise SystemExit("STATE_DIRECTORY is not set")

                    template = Path("${modsndYaml}")
                    output = Path(state_dir) / "config.yaml"

                    content = template.read_text()
                    content = Template(content).safe_substitute(**envs)

                    output.write_text(content)
                    output.chmod(0o644)
                  ''}";

                  serviceConfig = {
                    EnvironmentFile = lib.optional hasEnvironmentFile cfg.environmentFile;
                    DynamicUser = true;
                    ExecStart = "${lib.getExe pkgs.mosdns} start ${args}";
                    AmbientCapabilities = [ "CAP_NET_BIND_SERVICE" ];
                    CapabilityBoundingSet = [ "CAP_NET_BIND_SERVICE" ];
                    Restart = "always";
                    RestartSec = 10;

                    RuntimeDirectory = "mosdns";
                    StateDirectory = "mosdns";
                    StateDirectoryMode = "0700";
                    StandardOutput = "append:/var/log/mosdns.log";
                    StandardError = "inherit";
                  };
                  after = [ "network.target" ] ++ lib.optional usesMihomo "mihomo.service";
                  before = [ "nss-lookup.target" ];
                  wants = [ "nss-lookup.target" ];
                  wantedBy = [ "multi-user.target" ];
                };
            };
        };
    };
  };
}
