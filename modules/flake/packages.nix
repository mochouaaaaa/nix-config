{
  config,
  den,
  lib,
  inputs,
  ...
}:
let
  checkOnly = builtins.getEnv "NIX_CONFIG_CHECK" == "1";
in
{
  den.default.packages =
    { host }:
    _:
    lib.optionalAttrs (!checkOnly && host.class == "nixos" && !(host.wsl.enable or false)) {
      "${host.name}-vm" = config.flake.nixosConfigurations.${host.name}.config.system.build.vm;
    };

  den.aspects.packages.packages =
    { system, ... }:
    let
      pkgs = import (if system == "x86_64-darwin" then inputs.nixpkgs-darwin else inputs.nixpkgs) {
        inherit system;
      };
    in
    {
      mmdc = pkgs.writeShellApplication {
        name = "mmdc";
        runtimeInputs = [ pkgs.mermaid-cli ];
        text = ''
          exec ${pkgs.mermaid-cli}/bin/mmdc "$@"
        '';
      };

      # 自定义包
      # my-app = pkgs.callPackage ../../pkgs/my-app { };

      default = pkgs.hello;
    };

  den.schema.flake-system.includes = [ den.aspects.packages ];
}

# nix build .#hello
