{ inputs, self, ... }: {
  den.aspects.security.agenix.homeManager =
    {
      config,
      lib,
      pkgs,
      host,
      user,
      ...
    }:
    let
      recipient =
        if user.ageRecipient != null then
          user.ageRecipient
        else
          host.settings.security.agenix.homeManagerHostPubkey;
    in
    {
      imports = [
        inputs.agenix.homeManagerModules.default
        inputs.agenix-rekey.homeManagerModules.default
      ];
      age = {
        rekey = {
          masterIdentities = [
            {
              identity = "${inputs.mysecrets}/master.age";
              pubkey = lib.strings.trim (builtins.readFile "${inputs.mysecrets}/master.pub");
            }
          ];
          storageMode = "local";
          localStorageDir =
            self.outPath
            + "/secrets/rekeyed/home/${config.home.username}/${host.hostName}/${pkgs.stdenv.hostPlatform.system}";
        }
        // lib.optionalAttrs (recipient != null) { hostPubkey = recipient; };
        secrets = lib.mkMerge [
          host.settings.security.agenix.secrets.homeManager
          user.secrets
        ];
      };
    };
}
