{
  den,
  lib,
  inputs,
  config,
  ...
}:
let
  hostsDir = ../../hosts;
  directories = path: lib.filterAttrs (_: type: type == "directory") (builtins.readDir path);
  hosts = lib.concatLists (
    lib.mapAttrsToList (
      system: _:
      lib.mapAttrsToList (
        name: _:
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
          };
        in
        {
          inherit
            system
            name
            userName
            hostName
            ;
          fragments =
            map
              (path: {
                inherit path;
                value =
                  let
                    fragment = import path;
                  in
                  if builtins.isFunction fragment then
                    fragment (builtins.intersectAttrs (builtins.functionArgs fragment) fragmentArgs)
                  else
                    fragment;
              })
              (
                lib.filter (path: lib.hasSuffix ".nix" (toString path)) (
                  lib.filesystem.listFilesRecursive (hostsDir + "/${system}/${name}")
                )
              );
        }
      ) (directories (hostsDir + "/${system}"))
    ) (directories hostsDir)
  );
  names = map (host: host.hostName) hosts;
in
{
  imports = [ inputs.den.flakeModule ];
  den.default = {
    os._module.args = { inherit (config) myvars; };
    homeManager._module.args = { inherit (config) myvars; };
  };
  flake.den = den;
  den.migrations.user-host-content.acknowledged = true;

  # Merge host fragments through Den's option type; do not pre-evaluate or overwrite metadata.
  den.hosts =
    assert lib.assertMsg (
      builtins.length names == builtins.length (lib.unique names)
    ) "Host directory identities must be unique across systems.";
    lib.mkMerge (
      lib.concatMap (
        host:
        [
          {
            ${host.hostName} = {
              inherit (host) system;
              primaryUser = host.userName;
              users.${host.userName} = { };
              aspect = {
                inherit (host) name;
                includes = map (
                  fragment:
                  removeAttrs fragment.value [
                    "host"
                    host.userName
                  ]
                ) host.fragments;
                # den reads `<user>` only at the host aspect top level (entities/host.nix).
                ${host.userName}.includes = map (fragment: fragment.value.${host.userName}) (
                  builtins.filter (fragment: fragment.value ? ${host.userName}) host.fragments
                );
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
        ) host.fragments
      ) hosts
    );
}
