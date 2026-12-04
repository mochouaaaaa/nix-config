{
  config,
  inputs,
  lib,
  ...
}:
let
  checkOnly = builtins.getEnv "NIX_CONFIG_CHECK" == "1";
in
{
  # Host checks are emitted from Den's host scope, so host identity and system
  # come from the registered host instead of a parallel metadata output.
  den.default.checks =
    { host }:
    _:
    let
      pkgs = import (if host.system == "x86_64-darwin" then inputs.nixpkgs-darwin else inputs.nixpkgs) {
        inherit (host) system;
      };
      hostConfig =
        if host.class == "nixos" then
          config.flake.nixosConfigurations.${host.name}
        else if host.class == "darwin" then
          config.flake.darwinConfigurations.${host.name}
        else
          null;
      hostDrvPath =
        if checkOnly || hostConfig == null then
          null
        else
          builtins.unsafeDiscardStringContext hostConfig.config.system.build.toplevel.drvPath;
    in
    {
      "${host.name}-evaluation" =
        pkgs.writeText "${lib.replaceStrings [ "@" ] [ "-" ] host.name}-evaluation.json"
          (
            builtins.toJSON {
              inherit (host) name system class;
              toplevel = hostDrvPath;
            }
          );
    };

}
