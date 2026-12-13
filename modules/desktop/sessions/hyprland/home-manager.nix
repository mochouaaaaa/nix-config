{ den, ... }:
{
  den.aspects = {
    desktop.sessions.hyprland = {
      includes = [
        den.aspects.desktop.shell.noctalia
        den.aspects.desktop.shell.noctalia.hyprland
        den.aspects.desktop.launcher.vicinae.hyprland
        den.aspects.desktop.default-apps
      ];

      homeManager =
        {
          lib,
          pkgs,
          config,
          host,
          osConfig ? null,
          ...
        }:
        let
          systemHyprland = if osConfig == null then { } else osConfig.programs.hyprland or { };
          managedByNixos = systemHyprland.enable or false;
          withUWSM = managedByNixos && systemHyprland.withUWSM;
          displays = host.desktop.displays or [ ];
        in
        lib.mkMerge [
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
              settings = lib.optionalAttrs (displays != [ ]) {
                monitor =
                  map (display: {
                    output = display.name;
                    inherit (display) mode scale;
                    position = "auto";
                    bitdepth = 10;
                    cm = "auto";
                  }) displays
                  ++ [
                    {
                      output = "";
                      mode = "preferred";
                      position = "auto";
                      scale = 1;
                    }
                  ];
                config.xwayland.force_zero_scaling = true;
              };
              systemd = {
                enable = true;
                variables = [ "--all" ];
                enableXdgAutostart = true;
              };
              configType = "lua";
              extraConfig = lib.mkBefore ''
                ${lib.optionalString (displays != [ ]) ''
                  -- Home Manager has already registered the monitor settings above.
                  package.loaded["modules.monitors"] = true
                ''}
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
          }
          (lib.mkIf withUWSM {
            wayland.systemd.target = lib.mkForce "graphical-session.target";
            xdg.configFile."uwsm/env" = {
              enable = true;
              source = "${config.home.sessionVariablesPackage}/etc/profile.d/hm-session-vars.sh";
            };
          })
          (lib.mkIf managedByNixos {
            xdg.portal.extraPortals = [ systemHyprland.portalPackage ];
            wayland.windowManager.hyprland = {
              package = lib.mkForce null;
              portalPackage = lib.mkForce null;
              systemd.enable = lib.mkForce (!withUWSM);
            };
          })
        ];
    };
  };
}
