{ inputs, lib, ... }: {

  imports = [
    inputs.agenix-rekey.flakeModule
  ];

  perSystem =
    {
      pkgs,
      config,
      ...
    }:
    let
      filterAgenixConfigurations =
        configurations:
        pkgs.lib.filterAttrs (_: host: pkgs.lib.hasAttrByPath [ "age" "rekey" ] host.config) configurations;
    in
    {

      packages.agenix = config.agenix-rekey.package;

      agenix-rekey.nixosConfigurations = filterAgenixConfigurations inputs.self.nixosConfigurations;
      agenix-rekey.darwinConfigurations = filterAgenixConfigurations inputs.self.darwinConfigurations;
      agenix-rekey.homeConfigurations = filterAgenixConfigurations inputs.self.homeConfigurations;
      agenix-rekey.collectHomeManagerConfigurations = true;

    };

  den.aspects.security.agenix.settings.imports = [
    {
      options = {
        nixosHostPubkey = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          description = "NixOS host age recipient used by agenix-rekey.";
        };
        darwinHostPubkey = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          description = "Darwin host age recipient used by agenix-rekey.";
        };
        homeManagerHostPubkey = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          description = "Home Manager host age recipient used by agenix-rekey.";
        };
        secrets = lib.mkOption {
          type = lib.types.submodule {
            options = {
              nixos = lib.mkOption {
                type = lib.types.attrsOf lib.types.attrs;
                default = { };
                description = "NixOS agenix secrets for this host.";
              };
              darwin = lib.mkOption {
                type = lib.types.attrsOf lib.types.attrs;
                default = { };
                description = "nix-darwin agenix secrets for this host.";
              };
              homeManager = lib.mkOption {
                type = lib.types.attrsOf lib.types.attrs;
                default = { };
                description = "Home Manager agenix secrets for this host.";
              };
            };
          };
          default = { };
          description = "Per-platform agenix secret definitions for this host.";
        };
      };
    }
  ];

}
