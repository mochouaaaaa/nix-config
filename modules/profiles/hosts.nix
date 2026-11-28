{
  config,
  inputs,
  lib,
  ...
}:
{
  flake.aspects =
    { aspects, ... }:
    let
      flakeAspectsLib = inputs.flake-aspects.lib inputs.nixpkgs.lib;

      # Collect every named platform Aspect, including nested providers.
      # Provider paths are flattened to match the existing Host module names
      # (for example services.provides.ollama -> services-ollama).
      collectAspects =
        prefix: attrs:
        lib.concatMap (
          name:
          let
            aspect = attrs.${name};
            path = prefix ++ [ name ];
            isPlatformAspect =
              builtins.isAttrs aspect
              && (builtins.hasAttr "nixos" aspect || builtins.hasAttr "darwin" aspect);
            own = lib.optional isPlatformAspect {
              name = lib.concatStringsSep "-" path;
              inherit aspect;
            };
            nested =
              if builtins.isAttrs aspect && builtins.hasAttr "provides" aspect then
                collectAspects path aspect.provides
              else
                [ ];
          in
          own ++ nested
        ) (builtins.attrNames attrs);

      aspectEntries = collectAspects [ ] aspects;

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
              browsers = [ "chromium" "firefox" ];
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

      hostScopedAspects = lib.listToAttrs (
        lib.concatMap (
          host:
          let
            profile =
              hostProfiles.${host.hostName}
                or (throw "Host '${host.username}@${host.hostName}' has no Host Profile.");
            matchingAspects = lib.filter (
              entry:
              builtins.hasAttr profile.class entry.aspect
            ) aspectEntries;
          in
          map (
            entry:
            lib.nameValuePair "host.${host.username}.${host.hostName}.${entry.name}" {
              includes = [ entry.aspect ]
                ++ lib.optional (builtins.hasAttr "homeManager" entry.aspect) (
                  forwardHomeManager {
                    inherit (host) username;
                    intoClass = profile.class;
                    inherit (entry) aspect;
                  }
                );
              ${profile.class} = _: { };
            }
          ) matchingAspects
        ) (lib.attrValues config.hosts)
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
        includes = lib.concatMap (
          aspect:
          [
            aspect
            (forwardHomeManager {
              inherit (host) username;
              intoClass = profile.class;
              inherit aspect;
            })
          ]
        ) roles
        ++ lib.optionals (host.hostName == "nixos") [
          aspects.editors._.neovim._.preservation
        ];

        ${profile.class} = _: { };
      }
    ) config.hosts)
    // hostScopedAspects;
}