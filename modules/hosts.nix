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

  moduleArgs = host: {
    inherit inputs self;
    inherit (host) homeManagerNixpkgsInput;
    inherit (config) myvars;
  };

  nixFiles =
    dir:
    let
      entries = builtins.readDir dir;
    in
    lib.concatMap (
      file:
      let
        path = dir + "/\${file}";
        type = entries.\${file};
      in
      if type == "directory" then
        nixFiles path
      else if type == "regular" && file != "_den.nix" && lib.hasSuffix ".nix" file then
        [ path ]
      else
        [ ]
    ) (builtins.attrNames entries);

  mkHost =
    name: host:
    {
      \${host.system}.\${host.hostName} = {
        inherit (host) system hostName;
        aspect = den.aspects.hosts.\${name};
        intoAttr = [
          (if host.class == "darwin" then "darwinConfigurations" else "nixosConfigurations")
          name
        ];
        homeManagerNixpkgsInput = host.homeManagerNixpkgsInput;

        users.\${host.username}.classes = [ "homeManager" ];

        home-manager.module =
          inputs.\${host.homeManagerInput}.\${host.class + "Modules"}.home-manager;

        instantiate =
          args:
          inputs.\${host.osInput}.lib.\${
            if host.class == "darwin" then "darwinSystem" else "nixosSystem"
          } {
            inherit (args) modules;
            specialArgs = moduleArgs host;
          };
      };
    };

  mkAspect =
    name: host:
    let
      hostFiles = lib.listToAttrs (
        map (
          path:
          let
            relativePath = lib.removePrefix "\${toString host.path}/" (toString path);
            aspectName = lib.removeSuffix ".nix" (lib.replaceStrings [ "/" ] [ "." ] relativePath);
            imported = import path;
          in
          {
            name = aspectName;
            value =
              if relativePath == "versions.nix" then
                imported
              else
                { \${host.class} = imported; };
          }
        ) (nixFiles host.path)
      );

      composition = import (host.path + "/_den.nix") { inherit den; };
      aspects = hostFiles // { inherit composition; };
    in
    {
      inherit name;
      value = {
        provides = aspects;
        includes = builtins.attrValues aspects;

        \${host.class} = {
          imports = lib.optionals (host.class == "nixos" && host.nixosWsl) [
            host.nixosWslModule
          ];
          home-manager.extraSpecialArgs = moduleArgs host;
        };
      };
    };
in
{
  flake.lib.hostMetadata = registry.hostMetadata;

  den.schema.user.includes = [ den.batteries.host-aspects ];

  den.hosts = lib.foldl' lib.recursiveUpdate { } (
    lib.mapAttrsToList mkHost registry.hosts
  );

  den.aspects.hosts = builtins.listToAttrs (
    lib.mapAttrsToList mkAspect registry.hosts
  );
}
