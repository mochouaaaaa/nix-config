_: {
  den.aspects.agenix = {
    nixos =
      {
        self,
        inputs,
        config,
        lib,
        pkgs,
        host,
        ...
      }:
      let
        inherit (inputs) mysecrets;
      in
      {

        imports = [
          inputs.agenix.nixosModules.default
          inputs.agenix-rekey.nixosModules.default
        ];

        services.openssh.enable = true;

        age = {
          rekey = {
            masterIdentities = [
              {
                identity = "${mysecrets}/master.age";
                pubkey = lib.strings.trim (builtins.readFile "${mysecrets}/master.pub");
              }
            ];
            storageMode = "local";
            localStorageDir =
              self.outPath + "/secrets/rekeyed/nixos/${host.hostName}/${pkgs.stdenv.hostPlatform.system}";
          }
          // lib.optionalAttrs (host.settings.agenix.nixosHostPubkey != null) {
            hostPubkey = host.settings.agenix.nixosHostPubkey;
          };

          secrets = {
            subscription = {
              rekeyFile = "${mysecrets}/nixos/subscription.age";
            };
            next_dns_server = {
              rekeyFile = "${mysecrets}/nixos/next_dns_server.env";
            };
          }
          // host.settings.agenix.secrets.nixos;
        };

        profiles.services.dns.mosdns.environmentFile = config.age.secrets.next_dns_server.path;

      };
  };
}
