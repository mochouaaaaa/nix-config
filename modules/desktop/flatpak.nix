{ inputs, ... }:
{
  den.quirks.flatpak-apps.description = "Flatpak applications and per-application overrides.";

  den.aspects.desktop.flatpak = {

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
          if ${lib.getExe pkgs.curl} -fsSI --connect-timeout 3 --max-time 5 "$mirror/summary.idx" >/dev/null; then
            url=$mirror
          fi
          if [[ "''${current%/}" != "$url" ]]; then
            "$flatpak" --user remote-modify flathub --url="$url"
          fi
        '';
      in
      {
        imports = [ inputs.nix-flatpak.homeManagerModules.nix-flatpak ];
        home.packages = [ pkgs.flatpak ];
        xdg.systemDirs.data = [ "${config.xdg.dataHome}/flatpak/exports/share" ];
        systemd.user.services = {
          flatpak-managed-install.Service.ExecStartPre = "${selectFlathub}";
          flatpak-managed-install-timer = lib.mkIf config.services.flatpak.update.auto.enable {
            Service.ExecStartPre = "${selectFlathub}";
          };
        };
        services.flatpak = {
          enable = true;
          overrides.settings = lib.mkMerge (
            [
              {
                global = {
                  # Match Flatpak's --unset-env even when merging an old GTK_THEME override.
                  Context.unset-environment = [ "GTK_THEME" ];
                  Environment.GTK_THEME = "";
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
            ++ map (app: lib.optionalAttrs (app ? overrides) { ${app.appId} = app.overrides; }) (
              lib.flatten flatpak-apps
            )
          );
          remotes = lib.mkOptionDefault [ flathub ];
          uninstallUnmanaged = false;
          update = {
            onActivation = false;
            auto = {
              enable = true;
              onCalendar = "weekly"; # Default value
            };
          };
          packages = lib.unique (map (app: removeAttrs app [ "overrides" ]) (lib.flatten flatpak-apps));
        };
      };

    persistHome.directories = [
      ".local/share/containers"
      ".local/share/flatpak"
      ".var/app"
    ];
    persist.directories = [ "/var/lib/flatpak" ];
  };
}
