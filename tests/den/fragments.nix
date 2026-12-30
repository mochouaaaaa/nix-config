{ den, lib, ... }:
let
  common = import ./_common.nix { inherit den lib; };
  inherit (common) discoverHosts rejects;
in
{
  fragments =
    (discoverHosts ./.).box == {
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

  duplicateHostNames = rejects (discoverHosts ./fixtures/duplicate);
  reservedUserName = rejects (discoverHosts ./fixtures/reserved);
  missingFragmentArgument = rejects (discoverHosts ./fixtures/missing-arg);
}
