{
  den,
  lib,
  pkgs,
}:
let
  # Exercise the real discovery and option merge, without instantiating a system.
  discovery = import ../../modules/den {
    inherit lib den;
    projectRoot = ./.;
    inputs = { };
    config = { };
  };
  hosts =
    (lib.evalModules {
      modules = [
        {
          options.hosts = lib.mkOption { type = lib.types.attrsOf (lib.types.attrsOf lib.types.anything); };
          config.hosts = discovery.den.hosts;
        }
      ];
    }).config.hosts;

  settings =
    aspects:
    let
      schema = import ../../modules/den/settings-type.nix {
        inherit lib;
        den = den // {
          inherit aspects;
        };
      };
    in
    (lib.evalModules { modules = schema.den.schema.host.imports; }).config.settings;
  flag = lib.mkOption {
    type = lib.types.bool;
    default = true;
  };
  rejects = value: !(builtins.tryEval (builtins.deepSeq value true)).success;

  # Use the registered Den classifier but a finite tree, not the host graph.
  select =
    (import ../../modules/den/selectors.nix {
      inherit lib;
      den = den // {
        aspects.group = {
          app.name = "app";
          nested.tool.name = "tool";
          selected = { };
          all = { };
          settings = { };
          includes = [ ];
          nix.payload = { };
          persist.directories = [ ];
        };
      };
    }).den.lib.selectAspects;
  selectGroup =
    args:
    select (
      {
        path = [ "group" ];
        enabled = [ ];
      }
      // args
    );

  # Evaluate only the collectors' data, not the generated scripts or HM modules.
  flatpak =
    apps:
    (
      (import ../../modules/desktop/flatpak.nix { inputs = { }; }).den.aspects.desktop.flatpak.homeManager
        {
          inherit lib;
          config = { };
          pkgs = { };
          flatpak-apps = apps;
        }
    ).services.flatpak;
  noctalia =
    (import ../../modules/desktop/shell/noctalia/themes.nix).den.aspects.desktop.shell.noctalia;
  sessionTemplate =
    session:
    (import (../../modules/desktop/shell/noctalia/desktop + "/${session}.nix"))
    .den.aspects.desktop.shell.noctalia.${session}.noctalia-templates;
  cases = {
    fragments =
      hosts.box == {
        system = "x86_64-linux";
        primaryUser = "alice";
        users.alice = { };
        settings = {
          enabled = true;
          extra = true;
        };
        aspect = {
          name = "alice@box";
          includes = [ { nixos.example = "box"; } ];
          alice.includes = [
            { homeManager.example = "alice"; }
            { user.description = "Alice"; }
          ];
        };
      };
    rootNames =
      (settings {
        nix.settings.ok = flag;
        persist.settings.ok = flag;
      }) == {
        nix.ok = true;
        persist.ok = true;
      };
    nested =
      (settings {
        group.app.settings = {
          options.ok = flag;
          config.ok = false;
        };
      }).group.app.ok == false;
    payloads =
      settings {
        group = {
          nix.settings.cores = 2;
          persist.settings.label = "data";
        };
      } == { };
    classConflict = rejects (settings {
      group.nix.settings.ok = flag;
    });
    quirkConflict = rejects (settings {
      group.persist.settings.options.ok = flag;
    });
    importConflict = rejects (settings {
      group.persist.settings.imports = [ { options.ok = flag; } ];
    });
    childConflict = rejects (settings {
      group.settings.app = flag;
      group.app.settings.ok = flag;
    });
    invalidSettings = rejects (settings {
      group.settings = false;
    });
    selections =
      map (a: a.name) (selectGroup {
        enabled = [
          "nested.tool"
          "app"
          "nested.tool"
        ];
      }) == [
        "tool"
        "app"
      ];
    explicitClass =
      selectGroup {
        choices = [ "nix" ];
        enabled = [ "nix" ];
      } == [ { payload = { }; } ];
    invalidGroup = rejects (selectGroup {
      path = [ "missing" ];
    });
    classGroup = rejects (selectGroup {
      path = [
        "group"
        "nix"
      ];
    });
    emptyGroup = rejects (selectGroup {
      path = [ ];
    });
    invalidNames =
      lib.all
        (
          name:
          rejects (selectGroup {
            enabled = [ name ];
          })
        )
        [
          ""
          "nested..tool"
          "app.missing"
          "all"
          "selected"
          "settings"
          "includes"
          "nix"
          "persist"
        ];
    invalidChoices =
      lib.all
        (
          name:
          rejects (selectGroup {
            choices = [ name ];
          })
        )
        [
          "missing"
          "nix.payload"
          "persist.directories"
          "selected"
        ];
    notAllowed = rejects (selectGroup {
      choices = [ "app" ];
      enabled = [ "nested.tool" ];
    });

    flatpakPackages =
      let
        app = {
          appId = "test.app";
        };
      in
      (flatpak [
        [ app ]
        [ (app // { overrides.Context.sockets = [ "x11" ]; }) ]
      ]).packages == [ app ];
    invalidFlatpak = rejects (flatpak [ { origin = "flathub"; } ]).packages;
    sessionTemplates =
      lib.all
        (
          session:
          let
            result = noctalia.homeManager {
              inherit lib;
              noctalia-templates = [
                (sessionTemplate session)
                {
                  builtin_ids = [
                    session
                    "gtk4"
                  ];
                  homeManager.example = true;
                }
              ];
            };
          in
          result.programs.noctalia.settings.theme.templates.builtin_ids == [
            session
            "gtk4"
          ]
          && result.imports == [ { example = true; } ]
        )
        [
          "hyprland"
          "niri"
          "umbriel"
        ];
  };
  failed = builtins.attrNames (lib.filterAttrs (_: ok: !ok) cases);
in
assert lib.assertMsg (
  failed == [ ]
) "Den interface checks failed: ${lib.concatStringsSep ", " failed}";
pkgs.writeText "den-interfaces.json" (builtins.toJSON cases)
