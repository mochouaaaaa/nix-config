{
  den,
  inputs,
  lib,
  self,
  ...
}:
{
  den.aspects.development-shells.devShells =
    { system, pkgs, ... }:
    let
      shellPkgs =
        if system == "x86_64-darwin" then
          import inputs.nixpkgs-darwin {
            inherit system;
            config.allowUnfree = true;
          }
        else
          pkgs;
      deploySupported =
        system != "x86_64-darwin"
        && builtins.hasAttr system inputs.deploy-rs.packages
        && builtins.hasAttr "deploy-rs" shellPkgs;
    in
    {
      default = shellPkgs.mkShell {
        name = "nix flake";
        packages =
          with shellPkgs;
          [
            just
            statix
            deadnix
          ]
          ++ lib.optional deploySupported shellPkgs.deploy-rs;

        shellHook = ''
          echo -e "\033[1;32m==> Welcome to Nix-Config ✅\033[0m"
        '';
      };

      agenix = shellPkgs.mkShell {
        name = "agenix";
        packages = [ shellPkgs.age ];
        nativeBuildInputs = [ inputs.agenix-rekey.packages.${system}.default ];
        AGENIX_REKEY_ADD_TO_GIT = true;
      };
    };

  den.aspects.deployment-checks.checks =
    { system, ... }:
    if
      system != "x86_64-darwin"
      && builtins.hasAttr system inputs.deploy-rs.packages
      && builtins.getEnv "NIX_CONFIG_CHECK" != "1"
    then
      inputs.deploy-rs.lib.${system}.deployChecks self.deploy
    else
      { };

  den.schema.flake-system.includes = [
    den.aspects.development-shells
    den.aspects.deployment-checks
  ];
}
