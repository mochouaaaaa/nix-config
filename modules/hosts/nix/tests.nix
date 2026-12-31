{ den, ... }: {
  den.aspects.nix-config.tests =
    { hostConfig, ... }:
    let
      inherit (den.lib.test) rejects evalAttribute;
    in
    {
      test-cacheSettings = {
        expr = builtins.elem "https://cache.nixos.org?priority=20" hostConfig.nix.settings.extra-substituters;
        expected = true;
      };
      test-cacheAcceptsMirrorWithoutKey = {
        expr = (evalAttribute "nix-caches" { url = "https://cache.example.org"; }).publicKey;
        expected = null;
      };
      test-rejects-missing-url = {
        expr = rejects (evalAttribute "nix-caches" { publicKey = "example"; });
        expected = true;
      };
      test-rejects-empty-key = {
        expr = rejects (
          evalAttribute "nix-caches" {
            url = "https://cache.example.org";
            publicKey = "";
          }
        );
        expected = true;
      };
    };
}
