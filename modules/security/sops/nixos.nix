{
  den.aspects.security.sops.nixos =
    { config, host, ... }:
    let
      configHome = config.home-manager.users.${host.primaryUser}.xdg.configHome;
    in
    {
      sops = {
        defaultSopsFile = ./secrets.yaml;
        age.keyFile = "${configHome}/sops/age/keys.txt";
        age.generateKey = false;
        secrets = {
          next_dns_server = { };
          subscription = { };
        };
      };

      profiles.services.dns.mosdns.environmentFile = config.sops.secrets.next_dns_server.path;

    };
}
