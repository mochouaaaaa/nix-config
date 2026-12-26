{
  den,
  inputs,
  lib,
  self,
  withSystem,
  ...
}:
let
  hosts = lib.concatMap builtins.attrValues (builtins.attrValues den.hosts);
  deployableHosts = builtins.filter (
    host:
    host.settings.deploy.enable
    && host.intoAttr != [ ]
    && builtins.elem host.class [
      "nixos"
      "darwin"
    ]
    && !(host.wsl.enable or false)
  ) hosts;
  nonEmptyString = lib.types.addCheck lib.types.str (value: value != "");

  deployLibFor =
    system:
    if system == "x86_64-darwin" then
      withSystem system (
        { pkgs, ... }:
        let
          # The flake exposes its activation library through this function.
          # Supply the packaged binary directly, without extending nixpkgs.
          deployPkgs = pkgs // {
            deploy-rs.deploy-rs = pkgs.deploy-rs;
          };
        in
        (inputs.deploy-rs.overlays.default deployPkgs pkgs).deploy-rs.lib
      )
    else
      inputs.deploy-rs.lib.${system};

  targetsByName =
    let
      names = map (host: lib.defaultTo host.hostName host.settings.deploy.nodeName) deployableHosts;
      duplicates = builtins.attrNames (
        lib.filterAttrs (_: group: builtins.length group > 1) (lib.groupBy (name: name) names)
      );
    in
    assert lib.assertMsg (duplicates == [ ])
      "Duplicate deployment node names (${lib.concatStringsSep ", " duplicates}); set host.settings.deploy.nodeName explicitly.";
    builtins.listToAttrs (lib.zipListsWith lib.nameValuePair names deployableHosts);

  targetMetadata = host: {
    inherit (host) name class system;
    inherit (host.settings.deploy) sshUser port;
    hostname = lib.defaultTo host.hostName host.settings.deploy.hostname;
    buildUser = lib.defaultTo host.settings.deploy.sshUser host.settings.deploy.buildUser;
    toplevel = lib.showAttrPath (
      host.intoAttr
      ++ [
        "config"
        "system"
        "build"
        "toplevel"
      ]
    );
  };

  mkNode =
    name: host:
    let
      target = deploymentTargets.${name};
    in
    {
      inherit (target) hostname sshUser;
      inherit (host.settings.deploy) remoteBuild;
      sshOpts = [
        "-p"
        (toString target.port)
      ];
      fastConnection = true;

      profiles.system = {
        user = "root";
        activationTimeout = 1800;
        path = (deployLibFor host.system).activate.${host.class} (lib.getAttrFromPath host.intoAttr self);
      };
    };
  deploymentTargets = builtins.mapAttrs (_: targetMetadata) targetsByName;
in
{
  den.aspects.deploy.settings = {
    nodeName = lib.mkOption {
      type = lib.types.nullOr nonEmptyString;
      default = null;
    };
    sshUser = lib.mkOption {
      type = nonEmptyString;
      default = "root";
    };
    buildUser = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "SSH user for a remote Nix store; defaults to sshUser.";
    };
    port = lib.mkOption {
      type = lib.types.port;
      default = 22;
    };
    remoteBuild = lib.mkOption {
      type = lib.types.bool;
      default = false;
    };
    enable = lib.mkEnableOption "deploy-rs deployment for this host";
    hostname = lib.mkOption {
      type = lib.types.nullOr nonEmptyString;
      default = null;
      description = "SSH hostname or address. Defaults to the Den host name.";
    };
  };

  flake.deploy.nodes = builtins.mapAttrs mkNode targetsByName;
  flake.lib.deploymentTargets = deploymentTargets;

  den.aspects.deploy.devShells =
    { system, ... }:
    withSystem system (
      { pkgs, ... }:
      lib.optionalAttrs (pkgs ? deploy-rs && lib.meta.availableOn pkgs.stdenv.hostPlatform pkgs.deploy-rs)
        {
          deploy = pkgs.mkShell {
            name = "deploy";
            packages = [ pkgs.deploy-rs ];
          };
        }
    );

  den.aspects.deploy.checks =
    { system, ... }:
    lib.optionalAttrs (builtins.getEnv "NIX_CONFIG_CHECK" != "1" && inputs.deploy-rs.lib ? ${system}) (
      let
        inherit (deployLibFor system) deployChecks;
        # Schema validation checks path strings without building their closures.
        schemaDeploy = builtins.fromJSON (
          builtins.unsafeDiscardStringContext (builtins.toJSON self.deploy)
        );
        localDeploy = self.deploy // {
          nodes = lib.intersectAttrs (lib.filterAttrs (
            _: host: host.system == system
          ) targetsByName) self.deploy.nodes;
        };
      in
      {
        inherit (deployChecks schemaDeploy) deploy-schema;
        inherit (deployChecks localDeploy) deploy-activate;
      }
    );

  den.schema.flake-system.includes = [ den.aspects.deploy ];
}
