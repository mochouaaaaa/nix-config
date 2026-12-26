{ lib, ... }:
{
  den.aspects.programs.desktop.security.bitwarden = {
    desktop-window-settings = [
      {
        hyprland = {
          window_rule = {
            match = {
              class = "^firefox$";
              title = "^(扩展：|扩展:|Extension:).*Bitwarden Password Manager.*$";
            };
            no_screen_share = true;
          };
          on =
            map
              (event: {
                _args = [
                  event
                  (lib.generators.mkLuaInline (builtins.readFile ./bitwarden.lua))
                ];
              })
              [
                "window.open"
                "window.title"
              ];
        };
      }
      {
        id = "bitwarden";
        hyprland.effects.no_screen_share = true;
      }
      {
        id = "bitwarden";
        title = "Bitwarden";
        floating = true;
        size = {
          width = 0.6;
          height = 0.7;
        };
      }
    ]
    ++
      map
        (target: {
          niri.window-rule._children = [
            { match._props.app-id = "^bitwarden$"; }
            { block-out-from = target; }
          ];
        })
        [
          "screencast"
          "screen-capture"
        ];

    persistHome.directories = [
      {
        directory = ".config/Bitwarden";
        mode = "0700";
      }
    ];

    homeManager = { pkgs, ... }: {
      home.packages = [ pkgs.bitwarden-desktop ];

      programs.chromium.extensions = [
        { id = "nngceckbapebfimnlniiiahkandclblb"; }
      ];
    };

    gecko-profile = { pkgs, ... }: [
      {
        extensions = {
          packages = [ pkgs.nur.repos.rycee.firefox-addons.bitwarden ];
          settings."{446900e4-71c2-419f-a6a7-df9c091e268b}" = {
            force = true;
            permissions = [
              "<all_urls>"
              "*://*/*"
              "alarms"
              "clipboardRead"
              "clipboardWrite"
              "contextMenus"
              "idle"
              "storage"
              "tabs"
              "unlimitedStorage"
              "webNavigation"
              "webRequest"
              "webRequestBlocking"
              "notifications"
              "file:///*"
            ];
          };
        };
      }
    ];
  };

}
