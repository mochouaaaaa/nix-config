{
  inputs,
  den,
  lib,
  ...
}:
{
  flake-file.inputs.nix-unit = {
    url = "github:nix-community/nix-unit";
    inputs = {
      nixpkgs.follows = "nixpkgs";
      treefmt-nix.follows = "treefmt-nix";
      nix-github-actions.follows = "";
    };
  };

  imports = [ inputs.nix-unit.modules.flake.default ];

  den.classes.tests = { };

  perSystem =
    {
      config,
      pkgs,
      system,
      ...
    }:
    let
      testsFor =
        entity: hostConfig: homeConfig:
        (lib.evalModules {
          modules = [
            { _module.freeformType = lib.types.lazyAttrsOf lib.types.raw; }
            (den.lib.aspects.resolve "tests" entity.resolved)
          ];
          specialArgs = {
            inherit
              pkgs
              system
              homeConfig
              hostConfig
              ;
          };
        }).config;
    in
    {
      nix-unit = {
        tests = {
          hosts = lib.mapAttrs (
            _: host:
            let
              hostConfig =
                if host.intoAttr == [ ] then null else (lib.getAttrFromPath host.intoAttr inputs.self).config;
              homes = hostConfig.home-manager.users;
            in
            {
              host = testsFor host hostConfig homes.${host.primaryUser};
              users = lib.mapAttrs (_: user: testsFor user hostConfig homes.${user.userName}) host.users;
            }
          ) (den.hosts.${system} or { });
          homes = lib.mapAttrs (
            _: home: testsFor home null (lib.getAttrFromPath home.intoAttr inputs.self).config
          ) (den.homes.${system} or { });
        };
        package = pkgs.nix-unit;
        allowNetwork = true;
        inputs = inputs.self.inputs;
      };
      packages.nix-unit = config.nix-unit.package;
    };
}
