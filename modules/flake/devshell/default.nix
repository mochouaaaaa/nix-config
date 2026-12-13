{
  den,
  inputs,
  withSystem,
  lib,
  ...
}:
{
  den.aspects.development-shells.devShells =
    { system, ... }:
    withSystem system (
      { pkgs, ... }:
      let
        iets = inputs.iets.packages.${system}.default or null;
      in
      {
        default = pkgs.mkShell {
          name = "nix flake";
          packages = [
            pkgs.just
            pkgs.sops
            pkgs.age
            pkgs.statix
            pkgs.deadnix
          ]
          ++ lib.optional (iets != null) iets;
          shellHook = ''
            echo -e "\033[1;32m==> Welcome to Nix-Config ✅\033[0m"
          '';
        };
      }
    );

  den.schema.flake-system.includes = [ den.aspects.development-shells ];
}
