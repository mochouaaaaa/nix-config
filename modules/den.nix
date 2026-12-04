{
  den,
  lib,
  inputs,
  config,
  ...
}:
let
  hostsDir = ../hosts;
  hostDirectories = lib.filterAttrs (_: type: type == "directory") (builtins.readDir hostsDir);
  hostFiles =
    dir:
    lib.filter (file: lib.hasSuffix ".nix" (toString file)) (lib.filesystem.listFilesRecursive dir);

  loadModule =
    path:
    let
      imported = import path;
    in
    if builtins.isFunction imported then imported { inherit den inputs; } else imported;

  hostModules = lib.mapAttrs (
    name: _: map loadModule (hostFiles (hostsDir + "/${name}"))
  ) hostDirectories;

  hostMetadata = lib.mapAttrs (
    name: modules:
    let
      identity = lib.splitString "@" name;
      metadata = lib.foldl' (result: module: lib.recursiveUpdate result (module.host or { })) { } modules;
      isDarwin = lib.any (module: builtins.hasAttr "darwin" module) modules;
    in
    if builtins.length identity != 2 || lib.any (part: part == "") identity then
      throw "Invalid host directory '${name}', expected <username>@<hostname>."
    else if
      !(lib.any (module: builtins.hasAttr "nixos" module || builtins.hasAttr "darwin" module) modules)
    then
      throw "Host '${name}' must define a nixos or darwin class module."
    else
      {
        username = builtins.elemAt identity 0;
        hostName = builtins.elemAt identity 1;
        system = metadata.system or (if isDarwin then "x86_64-darwin" else "x86_64-linux");
        gpu = metadata.gpu or null;
        wsl = metadata.wsl or { };
        settings = metadata.settings or { };
      }
  ) hostModules;
  hostAspects = lib.mapAttrs (_: modules: {
    includes = map (module: builtins.removeAttrs module [ "host" ]) modules;
  }) hostModules;
  registeredHosts = lib.mapAttrs (name: host: {
    inherit (host)
      system
      hostName
      gpu
      wsl
      settings
      ;
    aspect = den.aspects.hosts.${name};
    users.${host.username}.classes = [
      "user"
      "homeManager"
    ];
  }) hostMetadata;
in
{
  imports = [ inputs.den.flakeModule ];

  den.default = {
    os._module.args = {
      inherit (inputs) self;
      inherit (config) myvars;
    };
    os.home-manager.extraSpecialArgs = { inherit inputs; };
    homeManager._module.args = {
      inherit (inputs) self;
      inherit (config) myvars;
    };
  };

  den.migrations.user-host-content.acknowledged = true;
  den.hosts = registeredHosts;
  den.aspects.hosts = hostAspects;

  den.schema.user.includes = [

  ];

}
