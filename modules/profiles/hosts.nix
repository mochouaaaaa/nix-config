{
  config,
  hostRegistry,
  inputs,
  lib,
  ...
}:
{
  options.hostScopedAspectPaths = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    description = ''
      Aspect paths that need a Host-scoped module entry. Paths use the
      flake.aspects tree, with "provides" as an explicit path component.
    '';
  };

  flake.aspects =
    { aspects, ... }:
    let
      flakeAspectsLib = inputs.flake-aspects.lib inputs.nixpkgs.lib;

      forwardHomeManager =
        {
          username,
          intoClass,
          aspect,
        }:
        flakeAspectsLib.forward {
          each = [ aspect ];
          fromClass = _: "homeManager";
          intoClass = _: intoClass;
          intoPath = _: [
            "home-manager"
            "users"
            username
          ];
          fromAspect = item: item;
        };

      # Resolve only explicitly registered paths. Enumerating the complete
      # aspects fixpoint here would make flake.aspects depend on itself.
      resolveHostScopedAspect =
        aspectPath:
        let
          path = lib.splitString "." aspectPath;
          aspect = lib.attrByPath path
            (throw "Unknown Host-scoped Aspect path '${aspectPath}'.")
            aspects;
          name = lib.concatStringsSep "-" (lib.filter (part: part != "provides") path);
        in
        {
          inherit name aspect;
        };

      hostScopedEntries = map resolveHostScopedAspect (lib.unique config.hostScopedAspectPaths);

      # Host names identify the machine role; usernames come from Host metadata.
      hostProfiles = {
        nixos = {
          class = "nixos";
          roles = [
            aspects.host
            aspects.workstation
            aspects.linux
            aspects.development-ides
            aspects."agents.codex"
            aspects."agents.antigravity"
          ];
        };

        darwin = {
          class = "darwin";
          roles = [
            aspects.host
            aspects.workstation
            aspects.desktop-api-clients
            (aspects.desktop-browsers {
              browsers = [
                "chromium"
                "firefox"
              ];
            })
            aspects.darwin
            aspects."agents.codex"
          ];
        };

        wsl = {
          class = "nixos";
          roles = [
            aspects.host
            aspects.linux
            aspects.wsl
            aspects.cli
          ];
        };

        remote = {
          class = "nixos";
          roles = [
            aspects.host
            aspects.cli
          ];
        };
      };

      hostScopedModules = lib.listToAttrs (
        lib.concatMap (
          host:
          let
            profile =
              hostProfiles.${host.hostName}
                or (throw "Host '${host.username}@${host.hostName}' has no Host Profile.");
            matchingAspects = lib.filter (entry: builtins.hasAttr profile.class entry.aspect) hostScopedEntries;
          in
          map (
            entry:
            lib.nameValuePair "host.${host.username}.${host.hostName}.${entry.name}" {
              includes = [
                entry.aspect
              ]
              ++ lib.optional (builtins.hasAttr "homeManager" entry.aspect) (forwardHomeManager {
                inherit (host) username;
                intoClass = profile.class;
                inherit (entry) aspect;
              });
              ${profile.class} = _: { };
            }
          ) matchingAspects
        ) (lib.attrValues hostRegistry.hostMetadata)
      );
    in
    (lib.mapAttrs' (
      _name: host:
      let
        profile =
          hostProfiles.${host.hostName}
            or (throw "Host '${host.username}@${host.hostName}' has no Host Profile.");
        roles = profile.roles ++ lib.optionals (host.hostName == "nixos") [ aspects.agenix ];
      in
      lib.nameValuePair "host.${host.username}.${host.hostName}" {
        includes = lib.concatMap (aspect: [
          aspect
          (forwardHomeManager {
            inherit (host) username;
            intoClass = profile.class;
            inherit aspect;
          })
        ]) roles;

        ${profile.class} = _: { };
      }
    ) hostRegistry.hostMetadata)
    // hostScopedModules;
}
