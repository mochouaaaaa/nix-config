{ den, inputs, ... }:
{
  flake-file.inputs.luciole.url = "github:noctalia-dev/luciole/cachix";

  den.aspects.desktop.luciole = {
    includes = [ den.aspects.binary-caches.noctalia ];
    desktop-window-settings = [
      {
        id = "dev.noctalia.luciole";
        floating = true;
        size = {
          width = 0.6;
          height = 0.7;
        };
        niri.effects = {
          min-width = 1145;
          min-height = 672;
        };
      }
    ];

    noctalia-templates.builtin_ids = [ "luciole" ];

    nixos.services.gvfs.enable = true;

    homeManager = { pkgs, ... }: {
      imports = [ inputs.luciole.homeModules.default ];

      programs.luciole = {
        enable = true;
        settings.browser = {
          view_mode = "grid";
          background_opacity = 0.78;
          chooser_show_preview = true;
          terminal_command = "kitty";
        };
      };

      xdg.portal = {
        extraPortals = [
          inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default
        ];
        config.common = {
          "org.freedesktop.impl.portal.FileChooser" = [
            "luciole"
          ];
        };
      };

      xdg.mimeApps.defaultApplications."inode/directory" = "dev.noctalia.luciole.desktop";
    };
  };
}
