{
  den.aspects.services.proxy.dae-mihomo.nixos =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.profiles.services.proxy;
      hasMosdns = config.profiles.services.dns.mosdns.enable;

      mosdnsDNS = config.profiles.services.dns.listen;
      mihomoDNS = "${cfg.mihomo.address}:${toString cfg.mihomo.dns.listen}";
      customDNS = if hasMosdns then mosdnsDNS else mihomoDNS;
      daeConfig = pkgs.writeText "dae.dae" config.services.dae.config;
    in
    {

      services.dae = {
        enable = true;

        config = ''
          global {
            log_level: warning
            wan_interface: auto
            dial_mode: domain++
            auto_config_kernel_parameter: true
            disable_waiting_network: true
          }

          # Mihomo SOCKS5 出口
          node {
            mihomo: 'socks5://${cfg.mihomo.address}:${toString cfg.mihomo.socks.port}'
          }

          dns {
            upstream {
              customDNS: 'tcp+udp://${customDNS}'
            }

            routing {
              request {
                # 屏蔽特定域名
                qname(suffix: mcdn.bilivideo.com) -> reject
                qname(suffix: mcdn.bilivideo.cn) -> reject
                qname(suffix: edge.mountaintoys.cn) -> reject
                qname(suffix: h2.smtcdns.net) -> reject

                fallback: customDNS
              }
            }
          }

          # 代理出口
          group {
            mihomo {
              policy: fixed(0)
            }
          }

          routing {
            # ==========================================
            # 进程规则
            # ==========================================

            # 代理程序自身直连，防止代理环路
            pname(mihomo) -> must_direct
            pname(clash) -> must_direct
            pname(clash-meta) -> must_direct
            pname(mosdns) -> must_rules

            # 系统及局域网相关服务
            pname(NetworkManager) -> direct
            pname(caddy) -> direct
            pname(kdeconnectd) -> direct
            pname(qbittorrent) -> direct
            pname(cloudflared) -> direct

            domain(suffix: cm.steampowered.com) -> direct
            domain(suffix: steamserver.net) -> direct
            domain(geosite: steam@cn) -> direct
            domain(suffix: bing.com) -> direct

            # 国内服务直连
            domain(geosite: epicgames@cn) -> direct
            domain(geosite: cloudflare@cn) -> direct
            domain(geosite: microsoft@cn) -> direct


            # ==========================================
            # IP 规则
            # ==========================================

            # 私有地址及局域网直连
            # dip(geoip:private) -> direct
            dip(192.168.1.0/24) -> direct
            dip(192.168.122.0/24) -> direct


            # 中国大陆 IP 直连
            dip(geoip:cn) -> direct

            # ==========================================
            # 最终规则
            # ==========================================

            # 中国大陆域名直连
            domain(geosite:cn) -> direct

            # 其他流量走 Mihomo
            fallback: mihomo
          }
        '';
      };

      systemd.services.dae-config = {
        description = "Install the declaratively selected Dae configuration";
        requires = lib.optional hasMosdns "mosdns.service";
        after = [ "mihomo.service" ] ++ lib.optional hasMosdns "mosdns.service";
        restartTriggers = [ daeConfig ];
        serviceConfig = {
          Type = "oneshot";
          RuntimeDirectory = "dae";
          RuntimeDirectoryMode = "0700";
          RuntimeDirectoryPreserve = "yes";
          ExecStart = "${pkgs.coreutils}/bin/install -m 0600 ${daeConfig} /run/dae/config.dae";
        };
      };

      systemd.services.dae = {
        requires = [ "dae-config.service" ];
        bindsTo = [ "mihomo.service" ];
        after = [
          "dae-config.service"
          "mihomo.service"
        ];
        partOf = [ "mihomo.service" ];
        restartTriggers = [ daeConfig ];
        serviceConfig.LoadCredential = lib.mkForce "config.dae:/run/dae/config.dae";
      };

    };
}
