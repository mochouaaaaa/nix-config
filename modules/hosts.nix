{
  inputs,
  lib,
  self,
  config,
  den,
  ...
}:

let
  registry = import ../lib/host-registry.nix {
    inherit inputs lib;
    inherit (config) hosts;
    hostsDir = ../hosts;
  };

  hostArgs = host: {
    inherit inputs self;
    inherit (host)
      username
      hostName
      system
      osInput
      class
      homeManagerNixpkgsInput
      ;
    inherit (config) myvars;
  };

  mkHost = name: host: {
    ${name} = {
      inherit (host) system;
      inherit (host) hostName;
      users.${host.username}.classes = [ "homeManager" ];
      home-manager.module = inputs.${host.homeManagerInput}.${host.class + "Modules"}.home-manager;
      instantiate =
        args:
        inputs.${host.osInput}.lib.${if host.class == "darwin" then "darwinSystem" else "nixosSystem"} {
          inherit (args) modules;
          specialArgs = hostArgs host;
        };
    };
  };

  mkAspect = name: host: {
    inherit name;
    value =
      let
        hostAspect =
          if builtins.pathExists (host.path + "/_den.nix") then
            import (host.path + "/_den.nix") {
              inherit
                den
                inputs
                lib
                self
                host
                ;
            }
          else
            { };
      in
      hostAspect
      // {
        ${host.class} = {
          imports = lib.optional host.nixosWsl host.nixosWslModule ++ [
            (hostAspect.${host.class} or { })
            (inputs.import-tree host.path)
          ];
          home-manager.extraSpecialArgs = hostArgs host;
        };
      };
  };
in
{
  flake.lib.hostMetadata = registry.hostMetadata;
  den.schema.user.includes = [ den.batteries.host-aspects ];
  den.hosts = lib.foldl' lib.recursiveUpdate { } (lib.mapAttrsToList mkHost registry.hosts);
  den.aspects = builtins.listToAttrs (lib.mapAttrsToList mkAspect registry.hosts);
}
