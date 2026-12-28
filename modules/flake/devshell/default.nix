{
  den,
  withSystem,
  ...
}:
{
  perSystem = { pkgs, ... }: {
    packages = den.lib.nh.denPackages { fromFlake = true; } pkgs;
  };

  den.aspects.development-shells.devShells =
    { system, ... }:
    withSystem system (
      { pkgs, ... }:
      {
        default = pkgs.mkShell {
          name = "nix flake";
          packages = [
            pkgs.just
            pkgs.statix
            pkgs.deadnix
            pkgs.nh
          ];
          shellHook = ''
            echo -e "\033[1;32m==> Welcome to Nix-Config ✅\033[0m"
          '';
        };
      }
    );

  den.schema.flake-system.includes = [ den.aspects.development-shells ];
}
