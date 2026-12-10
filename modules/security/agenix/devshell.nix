{
  den,
  inputs,
  withSystem,
  ...
}:
{
  den.aspects.security.agenix-shell.devShells =
    { system, ... }:
    withSystem system (
      { pkgs, ... }: {
        agenix = pkgs.mkShell {
          name = "agenix";
          packages = [ pkgs.age ];
          nativeBuildInputs = [ inputs.agenix-rekey.packages.${system}.default ];
          AGENIX_REKEY_ADD_TO_GIT = true;
        };
      }
    );
  den.schema.flake-system.includes = [ den.aspects.security.agenix-shell ];
}
