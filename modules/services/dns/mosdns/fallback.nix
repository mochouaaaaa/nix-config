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
      usesMihomoDNS =
        config.services.mihomo.enable
        && cfg.mihomoEnable
        && cfg.mihomoDNSListen != null
        && hasMihomoSubscription;
    in
    {
      profiles.services.dns.mosdns.settings.fallback =
        lib.optionals (!usesMihomoDNS) [
          {
            tag = "dns_nocn";
            type = "fallback";
            args = {
              primary = if hasEnvironmentFile then "nextdns" else "google";
              secondary = "quad9";
              threshold = 600;
              always_standby = false; # 并行
            };
          }
        ]
        ++ [
          {
            tag = "dns_cn";
            type = "fallback";
            args = {
              primary = "ali";
              secondary = "dnspod";
              threshold = 600;
              always_standby = false;
            };
          }
        ];
    };
}
