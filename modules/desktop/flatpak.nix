{
  den,
  inputs,
  lib,
  ...
}:
let
  inherit (lib) types;

in
{
  flake-file.inputs.nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";

  den.attributes.flatpak-apps = {
    description = "Flatpak applications and per-application overrides.";
    type = types.addCheck (types.attrsOf types.anything) (
      app: builtins.isString (app.appId or null) && app.appId != ""
    );
  };

  den.aspects.desktop.flatpak = {

    vicinae-extensions = {
      name = "flathub-search";
      author = "fbosch";
    };

    flatpak-apps = [
      { appId = "com.github.tchx84.Flatseal"; }
      { appId = "io.github.flattool.Warehouse"; }
    ];

    homeManager =
      {
        lib,
        pkgs,
        config,

        flatpak-apps,
        ...
      }:
      let
        # Keep distinct overrides for an app until Home Manager merges them.
        apps = lib.unique (lib.flatten flatpak-apps);
        flathub = {
          name = "flathub";
          location = "https://flathub.org/repo/flathub.flatpakrepo";
        };
        # nix-flatpak only adds missing remotes. Keep the official signing key and
        # change the URL of the same user remote before each managed transaction.
        selectFlathub = pkgs.writeShellScript "select-flathub-mirror" ''
          set -euo pipefail
          flatpak=${lib.getExe pkgs.flatpak}
          mirror=https://mirrors.ustc.edu.cn/flathub
          url=https://dl.flathub.org/repo
          current=$("$flatpak" --user remotes --columns=name,url | ${lib.getExe pkgs.gawk} '$1 == "flathub" { print $2 }')
          if [[ -z "$current" ]]; then
            "$flatpak" --user remote-add --if-not-exists flathub ${flathub.location}
          fi
          # A reachable index doesn't guarantee the transaction can fetch all objects.
          # On a systemd retry, skip the mirror even if the probe would still succeed.
          restarts=$(${config.systemd.user.systemctlPath} --user show "$1" --property=NRestarts --value) || restarts=unknown
          if [[ "$restarts" == 0 ]] && ${lib.getExe pkgs.curl} -fsSL --connect-timeout 3 --max-time 5 "$mirror/summary.idx" -o /dev/null; then
            url=$mirror
          fi
          if [[ "''${current%/}" != "$url" ]]; then
            echo "Switching Flathub to $url (restarts: $restarts)"
            "$flatpak" --user remote-modify flathub --url="$url"
          fi
        '';
        selectRemote.Service.ExecStartPre = "${selectFlathub} %n";
      in
      {
        imports = [ inputs.nix-flatpak.homeManagerModules.nix-flatpak ];
        home.packages = [ pkgs.flatpak ];
        xdg.systemDirs.data = [ "${config.xdg.dataHome}/flatpak/exports/share" ];
        systemd.user.services = {
          flatpak-managed-install = selectRemote;
          flatpak-managed-install-timer = lib.mkIf config.services.flatpak.update.auto.enable selectRemote;
        };
        services.flatpak = {
          packages = lib.unique (map (app: removeAttrs app [ "overrides" ]) apps);
          enable = true;
          overrides.settings = lib.mkMerge (
            [
              {
                global = {
                  Context.unset-environment = [
                    "GTK_THEME"
                    "GTK_IM_MODULE"
                    "QT_IM_MODULE"
                    "GLFW_IM_MODULE"
                    "SDL_IM_MODULE"
                    "GTK_PATH"
                    "QT_QPA_PLATFORMTHEME"
                    "QT_QPA_PLATFORMTHEME_QT6"
                  ];
                  Environment = {
                    GTK_THEME = "";
                    XMODIFIERS = "@im=fcitx";
                  };
                  "Session Bus Policy"."org.fcitx.Fcitx5" = "talk";
                  Context.filesystems = [
                    "xdg-config/gtk-3.0:ro"
                    "xdg-config/gtk-4.0:ro"
                    "xdg-data/themes:ro"
                    "xdg-data/icons:ro"
                    "~/.icons:ro"
                    # Home Manager's Fontconfig files and the fonts they reference live in the store.
                    "xdg-config/fontconfig:ro"
                    "${builtins.storeDir}:ro"
                  ];
                };
              }
            ]
            ++ map (app: { ${app.appId} = app.overrides; }) (builtins.filter (app: app ? overrides) apps)
          );
          remotes = lib.mkOptionDefault [ flathub ];
          restartOnFailure = {
            enable = true;
            restartDelay = "5s";
            exponentialBackoff = {
              enable = true;
              steps = 5;
              maxDelay = "1h";
            };
          };
          uninstallUnmanaged = false;
          update = {
            onActivation = false;
            auto = {
              enable = true;
              onCalendar = "weekly"; # Default value
            };
          };
        };
      };

    persistHome.directories = [
      ".local/share/containers"
      ".local/share/flatpak"
      ".var/app"
    ];
    persist.directories = [ "/var/lib/flatpak" ];
  };

  den.aspects.desktop.flatpak.tests =
    { homeConfig, ... }:
    let
      inherit (den.lib.test) rejects evalAttribute;
    in
    {
      test-flatpak-home-packages = {
        expr = lib.intersectLists (map (app: app.appId) homeConfig.services.flatpak.packages) [
          "com.github.tchx84.Flatseal"
          "io.github.flattool.Warehouse"
        ];
        expected = [
          "com.github.tchx84.Flatseal"
          "io.github.flattool.Warehouse"
        ];
      };
      test-flatpak-unique-packages = {
        expr = homeConfig.services.flatpak.packages;
        expected = lib.unique homeConfig.services.flatpak.packages;
      };
      test-flatpak-global-overrides = {
        expr = homeConfig.services.flatpak.overrides.settings.global.Environment.XMODIFIERS;
        expected = "@im=fcitx";
      };
      test-invalidFlatpak = {
        expr = rejects (evalAttribute "flatpak-apps" { origin = "flathub"; });
        expected = true;
      };
      test-invalidFlatpakAppId = {
        expr = rejects (evalAttribute "flatpak-apps" { appId = 7; });
        expected = true;
      };
      test-rejects-flatpak-apps = {
        expr = rejects (evalAttribute "flatpak-apps" [ ]);
        expected = true;
      };
    };
}
