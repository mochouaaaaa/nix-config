{ den, ... }: {
  den.aspects.security.sops.collect.tests =
    let
      inherit (den.lib.test) rejects evalAttribute;
    in
    {
      test-rejects-sopsNixos = {
        expr = rejects (evalAttribute "sopsNixos" { module = "bad"; });
        expected = true;
      };
      test-rejects-sopsDarwin = {
        expr = rejects (evalAttribute "sopsDarwin" { module = "bad"; });
        expected = true;
      };
      test-rejects-sopsHome = {
        expr = rejects (evalAttribute "sopsHome" { module = "bad"; });
        expected = true;
      };
      test-rejects-sopsHmLinux = {
        expr = rejects (evalAttribute "sopsHmLinux" { module = "bad"; });
        expected = true;
      };
    };

}
