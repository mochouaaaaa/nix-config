{
  den,
  lib,
  inputs,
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

  # 主机发现早于 Den 的 class 注册，不能在这里求值 den.classes。
  isReserved =
    name:
    builtins.elem name [
      "name"
      "includes"
      "host"
      "settings"
      "classes"
      "attributes"
      "structural"
      "options"
      "config"
      "imports"
      "_module"
      "_type"
      "os"
      "nixos"
      "darwin"
      "homeManager"
      "hmLinux"
      "hmDarwin"
      "darwinApplications"
    ];

  loadFragment =
    fragmentArgs: path:
    builtins.addErrorContext "while loading host fragment ${toString path}" (
      let
        inherit (fragmentArgs) userName;
        fragment = import path;
        requiredArgs =
          if builtins.isFunction fragment then
            lib.filterAttrs (name: optional: !optional && !(fragmentArgs ? ${name})) (
              builtins.functionArgs fragment
            )
          else
            { };
        missingArgs = builtins.attrNames requiredArgs;
        value =
          if builtins.isFunction fragment then
            assert lib.assertMsg (missingArgs == [ ])
              "Host fragment ${toString path} requires unavailable arguments: ${lib.concatStringsSep ", " missingArgs}.";
            fragment (lib.intersectAttrs (builtins.functionArgs fragment) fragmentArgs)
          else
            fragment;
      in
      assert lib.assertMsg (builtins.isAttrs value)
        "Host fragment ${toString path} must evaluate to an attribute set.";
      {
        # Split once. Only `host` is schema data; keep each aspect intact and lazy.
        metadata = lib.optional (value ? host) (
          lib.mkDefinition {
            file = toString path;
            value.${fragmentArgs.hostName} = value.host;
          }
        );
        userAspects = lib.optional (value ? ${userName}) value.${userName};
        hostAspect = removeAttrs value [
          "host"
          userName
        ];
      }
    );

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
      !isReserved userName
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

  hosts = lib.concatLists (
    lib.mapAttrsToList (
      system: _: lib.mapAttrsToList (name: _: mkHost system name) (directories (hostsDir + "/${system}"))
    ) (directories hostsDir)
  );

  uniqueHosts =
    candidates:
    let
      groups = lib.groupBy (host: host.hostName) candidates;
      duplicates = builtins.attrNames (lib.filterAttrs (_: group: builtins.length group > 1) groups);
    in
    assert lib.assertMsg (duplicates == [ ])
      "Host directory identities must be unique across systems. Duplicates: ${lib.concatStringsSep ", " duplicates}";
    candidates;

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
            includes = lib.filter (aspect: aspect != { }) (map (fragment: fragment.hostAspect) host.fragments);
            # den reads `<user>` only at the host aspect top level (entities/host.nix).
            ${host.userName}.includes = lib.concatMap (fragment: fragment.userAspects) host.fragments;
          };
        };
      }
    ]
    ++ lib.concatMap (fragment: fragment.metadata) host.fragments;
in
{
  flake-file.inputs.den.url = "github:denful/den";

  imports = [ inputs.den.flakeModule ];

  den.default = {
    os._module.args = { inherit (config) myvars; };
    homeManager._module.args = { inherit (config) myvars; };
  };

  # Den #694: disable the transitional user-aspects and mutual-provider defaults.
  # Only mutual-provider is opted back in (modules/hosts/default.nix). User roles
  # do not implicitly install host modules; see policies/darwin-applications.nix.
  den.migrations.user-host-content.acknowledged = true;

  # Merge host fragments through Den's option type; do not pre-evaluate or overwrite metadata.
  den.schema.host.includes = [ den.aspects.host-infrastructure ];
  den.hosts = lib.mkMerge (lib.concatMap hostDefinitions (uniqueHosts hosts));
}
