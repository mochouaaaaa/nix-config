{ den, ... }:
{
  den.aspects = {
    desktop.sessions.hyprland = {
      includes = [
        den.aspects.desktop-shell.provides.noctalia
        den.aspects.desktop-default-apps
      ];

      homeManager =
        {
          lib,
          pkgs,
          config,
          ...
        }:
        {
          services.cliphist.enable = true;

          xdg.configFile = {
            "hypr/.luarc.json".text = ''
              {
                "workspace": {
                  "library": [
                    "${pkgs.hyprland}/share/hypr/stubs"
                  ]
                },
                "diagnostics": {
                   "globals": [
                      "hl"
                   ]
                }
              }
            '';
          }
          // config.profiles.dotfileLink "hypr";

          home.pointerCursor.hyprcursor.enable = true;

          wayland.windowManager.hyprland = {
            enable = true;
            xwayland.enable = true;
            systemd = {
              enable = true;
              variables = [ "--all" ];
              enableXdgAutostart = true;
            };
            configType = "lua";
            extraConfig = lib.mkBefore ''
              require("init")

              hl.config({
                  render = {
                      cm_auto_hdr = 1,
                  },
                  cursor = {
                      no_hardware_cursors = false;
                      enable_hyprcursor = true;
                      -- warp_on_change_workspace = true;
                      -- no_warps = true;
                  };
              })
            '';
          };
        };
    };
  };
}
