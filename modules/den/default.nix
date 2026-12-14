{
  den,
  lib,
  inputs,
  platform,
  projectRoot,
  config,
  ...
}:
let
  hostsDir = projectRoot + "/hosts";

  directories = path: lib.filterAttrs (_: type: type == "directory") (builtins.readDir path);

  # 只收 .nix 文件；以 "_" 开头的当作辅助文件，跳过。
  isFragment =
    path:
    let
      base = baseNameOf (toString path);
    in
    lib.hasSuffix ".nix" base && !lib.hasPrefix "_" base;

  # 这些是 aspect 自己的字段，用户名不能和它们重名。
  reservedKeys = [
    "name"
    "includes"
    "host"
  ];

  loadFragment =
    fragmentArgs: path:
    let
      fragment = import path;
      value =
        if builtins.isFunction fragment then
          fragment (builtins.intersectAttrs (builtins.functionArgs fragment) fragmentArgs)
        else
          fragment;
    in
    assert lib.assertMsg (builtins.isAttrs value)
      "Host fragment ${toString path} must evaluate to an attribute set.";
    {
      inherit path value;
    };

  mkHost =
    system: name:
    let
      identity = den.lib.hostIdentity name;
      inherit (identity) userName hostName;
      fragmentArgs = {
        inherit
          userName
          hostName
          den
          inputs
          lib
          config
          ;
        # 和 config 是同一个东西（flake-parts 层的配置），换个名字避免和 aspect 里的 config 搞混。
        flakeConfig = config;
      };
    in
    assert lib.assertMsg (
      !builtins.elem userName reservedKeys
    ) "User name '${userName}' in hosts/${system}/${name} conflicts with a reserved aspect key.";
    {
      inherit
        system
        name
        userName
        hostName
        ;
      fragments = map (loadFragment fragmentArgs) (
        lib.filter isFragment (lib.filesystem.listFilesRecursive (hostsDir + "/${system}/${name}"))
      );
    };

  hostSystems = lib.filterAttrs (system: _: lib.hasSuffix "-${platform}" system) (
    directories hostsDir
  );

  hosts = lib.concatLists (
    lib.mapAttrsToList (
      system: _: lib.mapAttrsToList (name: _: mkHost system name) (directories (hostsDir + "/${system}"))
    ) hostSystems
  );

  names = map (host: host.hostName) hosts;
  duplicates = lib.attrNames (
    lib.filterAttrs (_: count: count > 1) (
      lib.foldl' (acc: n: acc // { ${n} = (acc.${n} or 0) + 1; }) { } names
    )
  );

  # 去掉 host 和用户的部分，剩下的是主机级 aspect。
  hostPart =
    host: fragment:
    removeAttrs fragment.value [
      "host"
      host.userName
    ];

  standaloneHome =
    { system, ... }:
    let
      intelDarwin = system == "x86_64-darwin";
    in
    {
      # The flat declaration also works for systems outside flakeExposed.
      inherit system;
      pkgs = import (if intelDarwin then inputs.nixpkgs-darwin else inputs.nixpkgs) {
        inherit system;
        inherit (den.lib.nixpkgs) config;
        overlays = [ den.lib.nixpkgs.common ];
      };
    }
    // lib.optionalAttrs intelDarwin {
      instantiate = inputs.home-manager-darwin.lib.homeManagerConfiguration;
    };

  hostDefinitions =
    host:
    [
      {
        ${host.hostName} = {
          inherit (host) system;
          primaryUser = host.userName;
          users.${host.userName} = { };
          aspect = {
            inherit (host) name;
            includes = lib.filter (aspect: aspect != { }) (map (hostPart host) host.fragments);
            # den reads `<user>` only at the host aspect top level (entities/host.nix).
            ${host.userName}.includes = lib.concatMap (
              fragment: lib.optional (fragment.value ? ${host.userName}) fragment.value.${host.userName}
            ) host.fragments;
          };
        };
      }
    ]
    ++ map (
      fragment:
      lib.mkDefinition {
        file = toString fragment.path;
        value.${host.hostName} = fragment.value.host or { };
      }
    ) (lib.filter (fragment: fragment.value ? host) host.fragments);
in
{
  imports = [ inputs.den.flakeModule ];

  den.default = {
    os._module.args = { inherit (config) myvars; };
    homeManager._module.args = { inherit (config) myvars; };
  };

  flake.den = den;
  den.migrations.user-host-content.acknowledged = true;

  den.homes = lib.listToAttrs (
    lib.concatMap (
      host:
      lib.optional (den.hosts.${host.system}.${host.hostName}.homeManagerMode == "standalone") {
        inherit (host) name;
        value = standaloneHome host;
      }
    ) hosts
  );

  # Merge host fragments through Den's option type; do not pre-evaluate or overwrite metadata.
  den.hosts =
    assert lib.assertMsg (duplicates == [ ])
      "Host directory identities must be unique across systems. Duplicates: ${lib.concatStringsSep ", " duplicates}";
    lib.mkMerge (lib.concatMap hostDefinitions hosts);
}
