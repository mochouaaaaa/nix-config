{ den, inputs, ... }:
{
  flake-file.inputs.zen-browser = {
    url = "github:0xc000022070/zen-browser-flake";
    inputs.nixpkgs.follows = "nixpkgs";
    inputs.home-manager.follows = "home-manager";
  };

  den.aspects.programs.browsers.zen = {
    desktop-window-settings =
      let
        id = [
          "zen"
          "zen-beta"
        ];
      in
      [
        {
          inherit id;
          niri.workspace = 2;
          niri.effects.opacity = 0.85;
        }
        {
          inherit id;
          title = [
            "设置"
            "Settings"
          ];
          floating = true;
        }
      ];

    includes = [
      (den.aspects.programs.browsers.gecko { browser = "zen-browser"; })
    ];

    noctalia-templates.homeManager =
      {
        config,
        pkgs,
        ...
      }:
      let
        profile = config.programs.zen-browser.profiles.${config.home.username};
        chromeDir = "${config.xdg.configHome}/zen/${profile.path}/chrome";
        templateUrl = "https://raw.githubusercontent.com/noctalia-dev/community-templates/bb0a4563e736d5bdce33b102be5f9117666e93c4/zen-browser";
        chromeTemplate = pkgs.fetchurl {
          url = "${templateUrl}/zen-userChrome.css";
          hash = "sha256-ruDrwSsVCU0yDDRtNJ5A8dsTIKuLbVeKyZSabm8CbUA=";
        };
        contentTemplate = pkgs.fetchurl {
          url = "${templateUrl}/zen-userContent.css";
          hash = "sha256-dMlYPj9WgFZw64Bh0r7sE3n/StfMy8FCNhyQmZSG9BI=";
        };
      in
      {
        # Zen resolves CSS imports against the real file location. Render the
        # complete stylesheets into the profile to keep the palette writable.
        programs.noctalia.settings.theme.templates.user = {
          zen-browser-chrome = {
            input_path = "${chromeTemplate}";
            output_path = "${chromeDir}/userChrome.css";
          };
          zen-browser-content = {
            input_path = "${pkgs.concatText "zen-userContent.css" [
              contentTemplate
              ./zen-browser-content.css
            ]}";
            output_path = "${chromeDir}/userContent.css";
          };
        };

        programs.zen-browser.profiles.${config.home.username}.settings."toolkit.legacyUserProfileCustomizations.stylesheets" =
          true;
      };

    persistHome.directories = [
      {
        directory = ".config/zen";
        mode = "0700";
      }
    ];

    hmDarwin = {
      programs.zen-browser.darwinDefaultsId = "org.mozilla.firefox.plist";
    };

    homeManager =
      {
        user,
        config,
        lib,
        ...
      }:
      let
        profile = config.programs.zen-browser.profiles.${user.userName};
      in
      {
        imports = [ inputs.zen-browser.homeModules.beta ];

        programs.zen-browser = {
          enable = true;

          profiles.${user.userName} = {
            settings = {
              "browser.startup.page" = 3;
              "ui.theme" = "system";
              "zen.view.sidebar-expanded" = true;
              "zen.view.use-single-toolbar" = false;
            };

            keyboardShortcuts = [
              {
                id = "zen-compact-mode-toggle";
                key = "e";
                modifiers.accel = true;
              }
            ];

            search.engines = {
              ddg.metaData.hidden = true;
              perplexity.metaData.hidden = true;
              wikipedia-zh-CN.metaData.hidden = true;
            };

            spacesForce = true;
            spaces = {
              "Rendezvous" = {
                icon = "🎭";
                position = 1000;
                theme = lib.mkForce {
                  type = "gradient";
                  colors = [ ];
                  opacity = 0.5;
                  texture = 0.0;
                };
              };
            };
            pinsForce = true;
            pins = {
              "GitHub" = {
                workspace = profile.spaces."Rendezvous".id;
                url = "https://github.com";
                position = 101;
                isEssential = false;
              };
            };

            sine = rec {
              enable = false;
              mods = lib.optionals enable [
                "253a3a74-0cc4-47b7-8b82-996a64f030d5" # Floating History
                "4ab93b88-151c-451b-a1b7-a1e0e28fa7f8" # No Sidebar Scrollbar
                "7190e4e9-bead-4b40-8f57-95d852ddc941" # Tab title fixes
                "803c7895-b39b-458e-84f8-a521f4d7a064" # Hide Inactive Workspaces
                "906c6915-5677-48ff-9bfc-096a02a72379" # Floating Status Bar
                "a6335949-4465-4b71-926c-4a52d34bc9c0" # Better Find Bar
                "c6813222-6571-4ba6-8faf-58f3343324f6" # Disable Rounded Corners
                "c8d9e6e6-e702-4e15-8972-3596e57cf398" # Zen Back Forward
                "cb15abdb-0514-4e09-8ce5-722cf1f4a20f" # Hide Extension Name
                "d8b79d4a-6cba-4495-9ff6-d6d30b0e94fe" # Better Active Tab
                "e122b5d9-d385-4bf8-9971-e137809097d0" # No Top Sites
                "f7c71d9a-bce2-420f-ae44-a64bd92975ab" # Better Unloaded Tabs
                "fd24f832-a2e6-4ce9-8b19-7aa888eb7f8e" # Quietify
                "context-menu-icons"
              ];
            };
          };

          # Zen ships its translations. Apply the locale to browser-created profiles too.
          policies.RequestedLocales = profile.settings."intl.locale.requested";
        };
      };
  };
}
