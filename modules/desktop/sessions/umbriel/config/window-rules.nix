{ lib, ... }:
let
  windowRules = import ../../../windows/_rules.nix {
    inherit lib;
    session = "umbriel";
  };
  floatingSize =
    size:
    lib.filterAttrs (_: axes: axes != { }) {
      default_floating_size_px = lib.filterAttrs (_: builtins.isInt) size;
      default_floating_size = lib.filterAttrs (_: builtins.isFloat) size;
    };
  mkRule =
    rule:
    (rule.effects or { })
    // {
      inherit (rule) match;
    }
    // lib.optionalAttrs (rule ? floating) { default_floating = rule.floating; }
    // lib.optionalAttrs (rule ? workspace) { default_workspace = rule.workspace; }
    // lib.optionalAttrs (rule ? size) (floatingSize rule.size);
in
{
  den.aspects.desktop.sessions.umbriel.homeManager =
    { desktop-window-settings, ... }:
    let
      inherit (windowRules desktop-window-settings) rules native;
    in
    {
      programs.umbriel.settings.window_rule = [
        {
          opacity = 0.78;
          blur = true;
          blur_optimized = false;
        }
        {
          match.title = "Picture(-| )in(-| )[Pp]icture";
          default_floating = true;
          default_pinned = true;
          default_position = {
            x = 20;
            y = 20;
            anchor = "bottom_right";
          };
        }
      ]
      ++ map mkRule rules
      ++ lib.catAttrs "window_rule" native;
    };
}
