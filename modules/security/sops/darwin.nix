{
  den.aspects.security.sops.darwin =
    { config, host, ... }:
    let
      configHome = config.home-manager.users.${host.primaryUser}.xdg.configHome;
    in
    {
      sops = {
        defaultSopsFile = ./secrets.yaml;
        age.keyFile = "${configHome}/sops/age/keys.txt";
        age.generateKey = false;
      };
    };
}
