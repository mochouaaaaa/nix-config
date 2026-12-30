{ den, withSystem, ... }:
{
  den.aspects.security.sops-shell.devShells =
    { system, ... }:
    withSystem system (
      { pkgs, ... }:
      {
        sops = pkgs.mkShell {
          name = "sops";
          packages = [
            pkgs.zsh
            pkgs.sops
            pkgs.age
          ];
        };
      }
    );

  den.schema.flake-system.includes = [ den.aspects.security.sops-shell ];
}
