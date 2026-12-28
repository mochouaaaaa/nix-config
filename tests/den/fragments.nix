{ den, lib, ... }:
let
  common = import ./_common.nix { inherit den lib; };
  inherit (common) hosts;
in
{
  fragments =
    hosts.box == {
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
}
