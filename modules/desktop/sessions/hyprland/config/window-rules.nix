{ lib, ... }:
let
  windowRules = import ../../../windows/_rules.nix {
    inherit lib;
    session = "hyprland";
  };
  dimension =
    axis: value: if builtins.isFloat value then "monitor_${axis} * ${toString value}" else value;
  mkRule =
    rule:
    (rule.effects or { })
    // {
      inherit (rule) match;
    }
    // lib.optionalAttrs (rule ? floating) { float = rule.floating; }
    // lib.optionalAttrs (rule ? workspace) { workspace = toString rule.workspace; }
    // lib.optionalAttrs (rule ? size) {
      size = [
        (dimension "w" rule.size.width)
        (dimension "h" rule.size.height)
      ];
    };

  floatingTitle = title: {
    match = { inherit title; };
    float = true;
  };
  defaults = [
    {
      name = "global-opacity";
      match.fullscreen = 0;
      opacity = "0.78 override 0.78 override 0.78 override";
    }
    {
      name = "fix-xwayland-drags";
      match = {
        class = "^$";
        title = "^$";
        xwayland = true;
        float = true;
        fullscreen = false;
        pin = false;
      };
      no_focus = true;
    }
    {
      match.xwayland = 1;
      no_initial_focus = true;
    }
    {
      match = {
        xwayland = 1;
        title = "win[0-9]+";
      };
      no_dim = true;
      no_shadow = true;
      rounding = 10;
    }
    {
      match = {
        float = true;
        xwayland = false;
      };
      center = true;
    }
    (floatingTitle "(Select|Open)( a)? (File|Folder)(s)?")
    (floatingTitle "File (Operation|Upload)( Progress)?")
    (floatingTitle ".* Properties")
    (floatingTitle "Save As")
    (floatingTitle "Library")
    {
      match.title = "Picture(-| )in(-| )[Pp]icture";
      float = true;
      pin = true;
      keep_aspect_ratio = true;
      move = [
        "100%-w-2%"
        "100%-w-3%"
      ];
    }
  ];
in
{
  den.aspects.desktop.sessions.hyprland.homeManager =
    { desktop-window-settings, ... }:
    let
      inherit (windowRules desktop-window-settings) rules native;
      launches = lib.catAttrs "launch" native;
    in
    {
      wayland.windowManager.hyprland.settings = {
        window_rule = defaults ++ map mkRule rules ++ lib.catAttrs "window_rule" native;
        on =
          lib.concatLists (lib.catAttrs "on" native)
          ++ lib.optional (launches != [ ]) {
            _args = [
              "workspace.created"
              (lib.generators.mkLuaInline ''
                function(ws)
                    if not ws.is_empty then
                        return
                    end
                    local special = ws.name and ws.name:match("^special:")
                    local key = special and ws.name or tostring(ws.id or ws.name)
                    for _, launch in ipairs(workspaceLaunches) do
                        if key == tostring(launch.workspace) then
                            hl.exec_cmd(launch.command, { workspace = key .. " silent" })
                        end
                    end
                end
              '')
            ];
          };
      }
      // lib.optionalAttrs (launches != [ ]) {
        workspaceLaunches._var = launches;
      };
    };
}
