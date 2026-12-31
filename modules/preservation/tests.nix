{ den, ... }: {
  den.aspects.preservation.collect.tests =
    {
      host,
      hostConfig,
      homeConfig,
      ...
    }:
    let
      inherit (den.lib.test) rejects evalAttribute;

      root = hostConfig.preservation.preserveAt.${host.settings.preservation.persistencePath};
    in
    {
      test-rejects-persist = {
        expr = rejects (evalAttribute "persist" { directories = [ 7 ]; });
        expected = true;
      };
      test-rejects-persistHome = {
        expr = rejects (evalAttribute "persistHome" { files = "bad"; });
        expected = true;
      };

      test-preserved-system-directory = {
        expr = builtins.any (entry: entry.directory == "/var/lib/nixos" && entry.inInitrd) root.directories;
        expected = true;
      };
      test-preserved-home-directory = {
        expr = builtins.elem "${homeConfig.home.homeDirectory}/Code" (
          map (entry: entry.directory) root.users.${homeConfig.home.username}.directories
        );
        expected = true;
      };

    };
}
