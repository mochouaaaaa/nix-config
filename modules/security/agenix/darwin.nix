{ inputs, self, ... }: {
  den.aspects.security = {
    agenix = {
      darwin =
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
            inputs.agenix.darwinModules.default
            inputs.agenix-rekey.darwinModules.default
          ];

          age = {
            secrets = host.settings.security.agenix.secrets.darwin;
            rekey = {
              masterIdentities = [
                {
                  identity = "${mysecrets}/master.age";
                  pubkey = lib.strings.trim (builtins.readFile "${mysecrets}/master.pub");
                }
              ];
              storageMode = "local";
              localStorageDir =
                self.outPath + "/secrets/rekeyed/darwin/${pkgs.stdenv.hostPlatform.system}/${host.hostName}";
            }
            // lib.optionalAttrs (host.settings.security.agenix.darwinHostPubkey != null) {
              hostPubkey = host.settings.security.agenix.darwinHostPubkey;
            };
          };
        };
    };
  };
}
