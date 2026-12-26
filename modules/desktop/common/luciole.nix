{ inputs, ... }:
{
  den.aspects.desktop.luciole = {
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

    homeManager = {
      imports = [ inputs.luciole.homeModules.default ];

      nix.settings = {
        extra-substituters = [ "https://noctalia.cachix.org" ];
        extra-trusted-public-keys = [
          "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
        ];
      };

      programs.luciole = {
        enable = true;
        settings.browser = {
          view_mode = "grid";
          background_opacity = 0.78;
          chooser_show_preview = true;
          terminal_command = "kitty";
        };
      };

      xdg.mimeApps.defaultApplications."inode/directory" = "dev.noctalia.luciole.desktop";
    };
  };
}
