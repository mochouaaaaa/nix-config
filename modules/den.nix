{
  inputs,
  lib,
  config,
  den,
  ...
}:

let
  hostsDir = ../hosts;
  hostDirectories = lib.filterAttrs (_: type: type == "directory") (builtins.readDir hostsDir);

  resolveHost =
    name: _:
    let
      parts = lib.splitString "@" name;
      versionsPath = hostsDir + "/${name}/versions.nix";
      metadata =
        if builtins.length parts != 2 || builtins.any (part: part == "") parts then
          throw "Invalid Host directory '${name}', expected <username>@<hostname>."
        else if !builtins.pathExists versionsPath then
          throw "Host '${name}' is missing versions.nix."
        else
          (import versionsPath).host or (throw "Host '${name}' must define host.system in versions.nix.");
      system = metadata.system or (throw "Host '${name}' must define host.system in versions.nix.");
    in
    {
      username = builtins.elemAt parts 0;
      hostName = builtins.elemAt parts 1;
      inherit system;
      wsl = metadata.wsl or { };
      path = hostsDir + "/${name}";
    };

  hosts = lib.mapAttrs resolveHost hostDirectories;
  hostMetadata = lib.mapAttrs (name: host: {
    inherit (host) username hostName system;
    class = config.den.hosts.${host.system}.${name}.class;
    nixosWsl = host.wsl.enable or false;
  }) hosts;

  nixFiles =
    dir:
    let
      entries = builtins.readDir dir;
    in
    lib.concatMap (
      file:
      let
        path = dir + "/${file}";
        type = entries.${file};
      in
      if type == "directory" then
        nixFiles path
      else if type == "regular" && file != "_den.nix" && lib.hasSuffix ".nix" file then
        [ path ]
      else
        [ ]
    ) (builtins.attrNames entries);

  mkHost = name: host: {
    inherit (host) system hostName wsl;
    aspect = den.aspects.hosts.${name};
    users.${host.username}.classes = [ "homeManager" ];
  };

  mkAspect = _: host: {
    includes = [
      den.batteries.user-aspects
    ]
    ++ map (
      path:
      let
        imported = import path;
      in
      if path == host.path + "/versions.nix" then builtins.removeAttrs imported [ "host" ] else imported
    ) (nixFiles host.path)
    ++ [ (import (host.path + "/_den.nix") { inherit den inputs; }) ];

    os.home-manager.extraSpecialArgs = { inherit inputs; };
  };
in
{
  imports = [ inputs.den.flakeModule ];

  den.default = {
    os._module.args = {
      inherit (inputs) self;
      inherit (config) myvars;
    };
    homeManager._module.args = {
      inherit (inputs) self;
      inherit (config) myvars;
    };
  };

  flake.lib.hostMetadata = builtins.deepSeq hostMetadata hostMetadata;

  den.schema.user.includes = [ den.batteries.host-aspects ];
  den.reservedKeys = [ "settings" ];
  den.schema.host =
    { config, ... }:
    {
      imports = [
        {
          options.settings = lib.mkOption {
            type = import ./forwarders/_settings-type.nix { inherit den lib; };
            default = { };
            description = "Per-aspect typed settings";
          };
        }
      ];

      instantiate =
        args:
        (
          if config.class == "darwin" then
            (if config.system == "x86_64-darwin" then inputs.nix-darwin else inputs.darwin).lib.darwinSystem
          else
            inputs.nixpkgs.lib.nixosSystem
        )
          {
            inherit (args) modules;
            specialArgs = { inherit inputs; };
          };
      home-manager.module = lib.mkIf (config.class == "darwin") (
        if config.system == "x86_64-darwin" then
          inputs.home-manager-darwin.darwinModules.home-manager
        else
          inputs.home-manager.darwinModules.home-manager
      );
    };

  den.hosts = lib.mapAttrs mkHost hosts;

  den.aspects.hosts = lib.mapAttrs mkAspect hosts;
}
