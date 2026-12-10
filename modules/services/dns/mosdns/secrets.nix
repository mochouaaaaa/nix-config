{ den, inputs, ... }:
{
  den.aspects.services.dns.mosdns.includes = [
    (den.lib.policy.when ({ hasAspect, ... }: hasAspect den.aspects.security.agenix) {
      nixos =
        { config, lib, ... }:
        {
          age.secrets.next_dns_server.rekeyFile = "${inputs.mysecrets}/nixos/next_dns_server.env";
          profiles.services.dns.mosdns.environmentFile =
            lib.mkDefault config.age.secrets.next_dns_server.path;
        };
    })
  ];
}
