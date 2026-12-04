{
  den.aspects.services.dns.provides.mosdns.nixos =
    {
      config,
      lib,
      ...
    }:
    let
      cfg = config.profiles.services.dns;
      hasEnvironmentFile = cfg.mosdns.environmentFile != null && cfg.mosdns.environmentFile != "";
      hasMihomoSubscription =
        config.profiles.services.proxy.mihomo.subscriptionEnvironmentFile != null
        && config.profiles.services.proxy.mihomo.subscriptionEnvironmentFile != "";
      mihomoAvailable = config.services.mihomo.enable && cfg.mihomoEnable && hasMihomoSubscription;
      dnsUsable = mihomoAvailable && cfg.mihomoDNSListen != null;
      socksUsable = mihomoAvailable && cfg.mihomoSocksAddress != null;
      proxyArgs =
        if dnsUsable then
          { addr = cfg.mihomoDNSListen; }
        else if socksUsable then
          { socks5 = cfg.mihomoSocksAddress; }
        else
          { };
      mkUpstream =
        upstream:
        let
          merged = upstream // proxyArgs;
        in
        if merged ? socks5 then builtins.removeAttrs merged [ "enable_http3" ] else merged;
      mkForwardUpstreams = upstreams: if dnsUsable then [ proxyArgs ] else map mkUpstream upstreams;
    in
    {
      profiles.services.dns.mosdns = {
        settings.upstreams =
          lib.optionals dnsUsable [
            {
              tag = "dns_nocn";
              type = "forward";
              args = {
                concurrent = 1;
                upstreams = [ proxyArgs ];
              };
            }
          ]
          ++ lib.optionals (!dnsUsable) [

            # --- Google DNS (DoH/DoT/H3) ---
            {
              tag = "google";
              type = "forward";
              args = {
                concurrent = 3;
                upstreams = mkForwardUpstreams [
                  {
                    addr = "https://dns.google/dns-query";
                    dial_addr = "2001:4860:4860::6464";
                  }
                  {
                    addr = "https://dns.google/dns-query";
                    dial_addr = "2001:4860:4860::0064";
                  }
                  {
                    addr = "https://dns.google/dns-query";
                    dial_addr = "2001:4860:4860::8844";
                  }
                  {
                    addr = "https://dns.google/dns-query";
                    dial_addr = "2001:4860:4860::8888";
                  }
                  {
                    addr = "https://dns.google/dns-query";
                    dial_addr = "8.8.4.4";
                  }
                  {
                    addr = "https://dns.google/dns-query";
                    dial_addr = "8.8.8.8";
                  }
                  {
                    addr = "tls://dns.google";
                    dial_addr = "8.8.4.4";
                    enable_pipeline = true;
                  }
                  {
                    addr = "tls://dns.google";
                    dial_addr = "2001:4860:4860::8888";
                    enable_pipeline = true;
                  }
                  {
                    addr = "tls://dns.google";
                    dial_addr = "8.8.8.8";
                    enable_pipeline = true;
                  }
                  {
                    addr = "https://dns.google/dns-query";
                    dial_addr = "2001:4860:4860::8844";
                    # enable_http3 = true;
                  }
                  {
                    addr = "https://dns.google/dns-query";
                    dial_addr = "8.8.4.4";
                    # enable_http3 = true;
                  }
                  {
                    addr = "https://dns.google/dns-query";
                    dial_addr = "2001:4860:4860::8888";
                    # enable_http3 = true;
                  }
                  {
                    addr = "https://dns.google/dns-query";
                    dial_addr = "8.8.8.8";
                    # enable_http3 = true;
                  }
                ];
              };
            }

            # --- Cloudflare DNS ---
            {
              tag = "cloudflare";
              type = "forward";
              args = {
                concurrent = 3;
                upstreams = mkForwardUpstreams [
                  {
                    addr = "https://1.1.1.1/dns-query";
                    dial_addr = "1.1.1.1";
                  }
                  {
                    addr = "tls://1.1.1.1";
                    dial_addr = "1.1.1.1";
                    enable_pipeline = true;
                  }
                ];
              };
            }

          ]
          ++ lib.optionals (!dnsUsable && hasEnvironmentFile) [

            # --- NextDNS ---
            {
              tag = "nextdns";
              type = "forward";
              args = {
                concurrent = 2;
                upstreams = mkForwardUpstreams [
                  {
                    addr = "https://dns.nextdns.io/\${DNS_ID}";
                    dial_addr = "\${DNS_V41}";
                    enable_http3 = true;
                  }
                  {
                    addr = "https://dns.nextdns.io/\${DNS_ID}";
                    dial_addr = "\${DNS_V61}";
                    enable_http3 = true;
                  }
                  {
                    addr = "tls://\${DNS_ID}.dns.nextdns.io";
                    dial_addr = "\${DNS_V42}";
                    enable_pipeline = true;
                  }
                ];
              };
            }

          ]
          ++ lib.optionals (!dnsUsable) [

            # --- Quad9 ---
            {
              tag = "quad9";
              type = "forward";
              args = {
                concurrent = 2;
                upstreams = mkForwardUpstreams [
                  {
                    addr = "https://dns11.quad9.net/dns-query";
                    dial_addr = "9.9.9.11";
                  }
                  {
                    addr = "https://dns11.quad9.net/dns-query";
                    dial_addr = "2620:fe::11";
                  }
                  {
                    addr = "tls://dns11.quad9.net";
                    dial_addr = "9.9.9.11";
                    enable_pipeline = true;
                  }
                  {
                    addr = "tls://dns11.quad9.net";
                    dial_addr = "2620:fe::11";
                    enable_pipeline = true;
                  }
                ];
              };
            }
          ]
          ++ [

            # --- 阿里 DNS ---
            {
              tag = "ali";
              type = "forward";
              args = {
                concurrent = 3;
                upstreams = [
                  {
                    addr = "https://dns.alidns.com/dns-query";
                    dial_addr = "223.6.6.6";
                  }
                  {
                    addr = "tls://dns.alidns.com";
                    dial_addr = "2400:3200:baba::1";
                    enable_pipeline = true;
                  }
                  {
                    addr = "tls://dns.alidns.com";
                    dial_addr = "223.5.5.5";
                    enable_pipeline = true;
                  }
                  {
                    addr = "https://dns.alidns.com/dns-query";
                    dial_addr = "223.5.5.5";
                    enable_http3 = true;
                  }
                  {
                    addr = "https://dns.alidns.com/dns-query";
                    dial_addr = "2400:3200::1";
                    enable_http3 = true;
                  }
                ];
              };
            }

            # --- DNSPod ---
            {
              tag = "dnspod";
              type = "forward";
              args = {
                concurrent = 3;
                upstreams = [
                  {
                    addr = "https://doh.pub/dns-query";
                    dial_addr = "1.12.12.12";
                  }
                  {
                    addr = "https://doh.pub/dns-query";
                    dial_addr = "120.53.53.53";
                  }
                  {
                    addr = "tls://dot.pub";
                    dial_addr = "1.12.12.12";
                    enable_pipeline = true;
                  }
                  {
                    addr = "tls://dot.pub";
                    dial_addr = "120.53.53.53";
                    enable_pipeline = true;
                  }
                ];
              };
            }

            # --- 本地主路由 DNS ---
            {
              tag = "local";
              type = "forward";
              args = {
                concurrent = 1;
                upstreams = [ { addr = "udp://192.168.1.1:53"; } ];
              };
            }

          ];
      };
    };
}
