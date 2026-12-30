{
  lib,
  hmLib ? null,
}:

(import ./recursive.nix { inherit lib; })
// lib.optionalAttrs (hmLib != null) {
  hm = hmLib;
}
