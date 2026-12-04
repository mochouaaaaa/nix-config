_: {
  den.aspects = {
    agenix = {
      darwin =
        {
          self,
          inputs,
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
                self.outPath + "/secrets/rekeyed/darwin/${pkgs.stdenv.hostPlatform.system}/${host.hostName}";
            };
          };
        };
    };
  };
}
