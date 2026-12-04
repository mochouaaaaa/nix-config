{
  den.default.nixos =
    {
      lib,
      ...
    }:
    {

      options.profiles.services.dns = {

        listen = lib.mkOption {
          type = lib.types.str;
          default = "127.0.0.1:5335";
          description = "The address and port to listen on.";
        };

        mihomoEnable = lib.mkOption {
          type = lib.types.bool;
          default = false;
          description = "Use Mihomo DNS as MosDNS upstream when Mihomo is configured.";
        };

        mihomoSocksAddress = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          internal = true;
          description = "Mihomo SOCKS endpoint supplied by the proxy aspect.";
        };

        mihomoDNSListen = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          internal = true;
          description = "Mihomo DNS endpoint supplied by the proxy aspect.";
        };

        mosdns = {
          enable = lib.mkOption {
            type = lib.types.bool;
            default = false;
            internal = true;
            description = "Whether the MosDNS aspect is included for this host.";
          };

          environmentFile = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            internal = true;
            description = "Agenix environment file required by MosDNS.";
          };
        };

      };
    };
}
