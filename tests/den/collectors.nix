{ den, lib, ... }:
let
  common = import ./_common.nix { inherit den lib; };
  inherit (common)
    collectVicinae
    firefox
    flatpak
    noctalia
    sessionTemplate
    ;
in
{
  vicinaeQuirkInstallsClash =
    (collectVicinae [
      {
        name = "vicinae-clash";
        author = "xiaozhuai";
      }
    ]).extensions == [ { name = "published-clash"; } ];

  vicinaeProviderPackages =
    let
      result = collectVicinae [
        [ firefox ]
        {
          name = "vicinae-clash";
          author = "xiaozhuai";
        }
        {
          inherit (firefox) name author;
          settings.entrypoints.search.alias = "ff";
        }
      ];
    in
    result.extensions == [
      { name = "published-firefox"; }
      { name = "published-clash"; }
    ];

  vicinaeProviderMerge =
    let
      result = collectVicinae [
        [ firefox ]
        {
          inherit (firefox) name author;
          settings.entrypoints.search.alias = "ff";
        }
      ];
      providers =
        (lib.evalModules {
          modules = [
            {
              options.providers = lib.mkOption { type = lib.types.attrsOf lib.types.anything; };
              config.providers = result.settings.providers;
            }
          ];
        }).config.providers;
    in
    providers."@knoopx/published-firefox" == {
      preferences.profile_dir = "/test/firefox";
      entrypoints.search.alias = "ff";
    };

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

  invalidFlatpak = common.rejects (flatpak [ { origin = "flathub"; } ]).packages;

  flatpakOverrideMerge =
    let
      app.appId = "test.app";
      result = flatpak [
        (app // { overrides.Context.sockets = [ "x11" ]; })
        (app // { overrides.Environment.QT_QPA_PLATFORM = "xcb"; })
      ];
      merged = lib.evalModules {
        modules = [
          {
            options.overrides = lib.mkOption { type = lib.types.attrsOf lib.types.anything; };
            config.overrides = result.overrides.settings;
          }
        ];
      };
    in
    result.packages == [ app ]
    &&
      merged.config.overrides."test.app" == {
        Context.sockets = [ "x11" ];
        Environment.QT_QPA_PLATFORM = "xcb";
      };

  conflictingWindowRules = common.rejects (
    (import ../../modules/desktop/windows/_rules.nix {
      inherit lib;
      session = "umbriel";
    })
      [
        {
          id = "app";
          floating = true;
        }
        {
          id = "app";
          floating = false;
        }
      ]
  );

  windowRulesStayInSession =
    let
      rulesFor =
        session:
        (import ../../modules/desktop/windows/_rules.nix { inherit lib session; }) [
          {
            id = "app";
            niri.workspace = 2;
          }
          { niri.window-rule = { }; }
        ];
    in
    (rulesFor "umbriel") == {
      rules = [ ];
      native = [ ];
    }
    &&
      (rulesFor "niri") == {
        rules = [
          {
            match.app-id = "^app$";
            workspace = 2;
          }
        ];
        native = [ { window-rule = { }; } ];
      };
  invalidFlatpakAppId = common.rejects (flatpak [ { appId = 7; } ]).packages;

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
}
