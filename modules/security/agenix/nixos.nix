{ inputs, self, ... }: {
  den.aspects.security.agenix = {
    nixos =
      {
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
          // lib.optionalAttrs (host.settings.security.agenix.nixosHostPubkey != null) {
            hostPubkey = host.settings.security.agenix.nixosHostPubkey;
          };

          secrets = host.settings.security.agenix.secrets.nixos;
        };

      };
  };
}
