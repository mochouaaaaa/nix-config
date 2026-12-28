{
  den,
  lib,
  pkgs,
}:
let
  context = { inherit den lib pkgs; };
  suites = {
    attributes = import ./attributes.nix context;
    collectors = import ./collectors.nix context;
    fragments = import ./fragments.nix context;
    selectors = import ./selectors.nix context;
    settings = import ./settings.nix context;
  };
  cases = lib.foldl' (left: right: left // right) { } (builtins.attrValues suites);
  failed = builtins.attrNames (lib.filterAttrs (_: ok: !ok) cases);
in
assert lib.assertMsg (failed == [ ]) "Den tests failed: ${lib.concatStringsSep ", " failed}";
true
