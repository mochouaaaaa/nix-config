{
  den.aspects.desktop.flatpak = {
    homeManager =
      {
        inputs,
        lib,
        pkgs,
        config,
        ...
      }:
      {
        imports = [ inputs.nix-flatpak.homeManagerModules.nix-flatpak ];
        home.packages = with pkgs; [ flatpak ];
        xdg.systemDirs.data = [
          "${config.home.homeDirectory}/.local/share/flatpak/exports/share"
        ];
        services.flatpak = {
          enable = true;
          overrides.global = {
            Context.filesystems = [
              "xdg-config/gtk-3.0:ro"
              "xdg-config/gtk-4.0:ro"
              "/nix/store:ro"
              "${config.home.homeDirectory}/.icons:ro"
              "${config.home.homeDirectory}/.local/share/fonts:ro"
            ];
          };
          remotes = lib.mkOptionDefault [
            {
              name = "flathub";
              location = "https://flathub.org/repo/flathub.flatpakrepo";
            }
          ];
          uninstallUnmanaged = false;
          update.auto.enable = false;
          packages = [
            "com.github.tchx84.Flatseal"
            "io.github.flattool.Warehouse"
          ];
        };
      };

    nixos = _: { };

    persistHome.directories = [
      ".local/share/containers"
      ".local/share/flatpak"
      ".var/app"
    ];
    persist.directories = [ "/var/lib/flatpak" ];
  };
}
