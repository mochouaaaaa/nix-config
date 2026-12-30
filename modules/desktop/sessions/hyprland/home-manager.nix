{ den, ... }:
{
  den.aspects = {
    desktop.sessions.hyprland = {
      includes = [
        den.aspects.desktop.portal.gtk
        den.aspects.desktop.default-apps
        den.aspects.desktop.luciole
        den.aspects.desktop.mission-center
      ];

      homeManager =
        {
          lib,
          pkgs,
          config,
          osConfig ? null,
          ...
        }:
        let
          systemHyprland = if osConfig == null then { } else osConfig.programs.hyprland or { };
          managedByNixos = systemHyprland.enable or false;
          withUWSM = managedByNixos && systemHyprland.withUWSM;
          displays = config.profiles.desktop.displays;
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
              settings = {
                config = {
                  render.cm_auto_hdr = 1;
                  cursor = {
                    no_hardware_cursors = false;
                    enable_hyprcursor = true;
                  };
                  xwayland = lib.optionalAttrs (displays != [ ]) { force_zero_scaling = true; };
                };
                bind = [
                  {
                    _args = [
                      "SUPER+CTRL+2"
                      (lib.generators.mkLuaInline ''hl.dsp.workspace.toggle_special("tg")'')
                    ];
                  }
                  {
                    _args = [
                      "SUPER+CTRL+3"
                      (lib.generators.mkLuaInline ''hl.dsp.workspace.toggle_special("wechat")'')
                    ];
                  }
                  {
                    _args = [
                      "SUPER+CTRL+4"
                      (lib.generators.mkLuaInline ''hl.dsp.workspace.toggle_special("matrix")'')
                    ];
                  }
                  {
                    _args = [
                      "SUPER+CTRL+1"
                      (lib.generators.mkLuaInline ''hl.dsp.workspace.toggle_special("music")'')
                    ];
                  }
                ];
              }
              // lib.optionalAttrs (displays != [ ]) {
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
