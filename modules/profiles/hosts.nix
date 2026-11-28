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

      # Collect named Aspects recursively, including nested providers such as
      # services._.ollama. Only forward an Aspect when both classes are defined
      # on that same Aspect.
      collectAspects =
        attrs:
        lib.concatMap (
          name:
          let
            aspect = attrs.${name};
            own =
              lib.optional
                (
                  builtins.isAttrs aspect
                  && builtins.hasAttr "nixos" aspect
                  && builtins.hasAttr "homeManager" aspect
                )
                aspect;
            nested =
              if builtins.isAttrs aspect && builtins.hasAttr "provides" aspect then
                collectAspects aspect.provides
              else
                [ ];
          in
          own ++ nested
        ) (builtins.attrNames attrs);

      matchingHomeManagerAspects = collectAspects aspects;

      forwardHomeManager =
        {
          username,
          intoClass,
        }:
        flakeAspectsLib.forward {
          each = matchingHomeManagerAspects;
          fromClass = _: "homeManager";
          intoClass = _: intoClass;
          intoPath = _: [
            "home-manager"
            "users"
            username
          ];
          fromAspect = aspect: aspect;
        };

      # Host names identify the machine role; usernames come from Host metadata.
      hostProfiles = {
        nixos = {
          class = "nixos";
        };

        darwin = {
          class = "darwin";
        };

        wsl = {
          class = "nixos";
        };

        remote = {
          class = "nixos";
        };
      };

      userScopedRoles = {
        inherit (aspects)
          desktop-hyprland
          desktop-niri
          desktop-kde
          desktop-cosmic
          desktop-umbriel
          desktop-flatpak
          ;
        services-ollama = aspects.services._.ollama;
      };

      userScopedAspects = lib.listToAttrs (
        lib.concatMap (
          host:
          lib.mapAttrsToList (
            name: aspect:
            lib.nameValuePair "host.${host.username}.${host.hostName}.${name}" {
              includes = [ aspect ];
              nixos = _: { };
            }
          ) userScopedRoles
        ) (lib.filter (host: host.hostName == "nixos") (lib.attrValues config.hosts))
      );
    in
    (lib.mapAttrs' (
      _name: host:
      let
        profile =
          hostProfiles.${host.hostName}
            or (throw "Host '${host.username}@${host.hostName}' has no Host Profile.");

      in
      lib.nameValuePair "host.${host.username}.${host.hostName}" {
        includes = [
          (forwardHomeManager {
            inherit (host) username;
            intoClass = profile.class;
          })
        ]
        ++ lib.optionals (host.hostName == "nixos") [
          aspects.editors._.neovim._.preservation
        ];

        ${profile.class} = _: { };
      }
    ) config.hosts)
    // userScopedAspects;
}
