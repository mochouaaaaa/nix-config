{ den, lib, ... }: {
  den.aspects.host-infrastructure.tests =
    let
      inherit (den.lib.test) rejects;
      # Exercise the real discovery and option merge, without instantiating a system.
      discovery =
        projectRoot:
        import ./default.nix {
          inherit lib den;
          inherit projectRoot;
          inputs = { };
          config = { };
        };
      discoverHosts =
        projectRoot:
        (lib.evalModules {
          modules = [
            {
              options.hosts = lib.mkOption { type = lib.types.attrsOf (lib.types.attrsOf lib.types.anything); };
              config.hosts = (discovery projectRoot).den.hosts;
            }
          ];
        }).config.hosts;

    in
    {
      test-fragments = {
        expr = (discoverHosts ./_fixtures).box;
        expected = {
          system = "x86_64-linux";
          primaryUser = "alice";
          users.alice = { };
          settings = {
            enabled = true;
            extra = true;
          };
          aspect = {
            name = "alice@box";
            includes = [ { nixos.example = "box"; } ];
            alice.includes = [
              { homeManager.example = "alice"; }
              { user.description = "Alice"; }
            ];
          };
        };
      };
      test-duplicateHostNames = {
        expr = rejects (discoverHosts ./_fixtures/fixtures/duplicate);
        expected = true;
      };
      test-reservedUserName = {
        expr = rejects (discoverHosts ./_fixtures/fixtures/reserved);
        expected = true;
      };
      test-missingFragmentArgument = {
        expr = rejects (discoverHosts ./_fixtures/fixtures/missing-arg);
        expected = true;
      };
    };
}
