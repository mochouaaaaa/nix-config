{ lib, ... }:
let
  windowRules = import ../../../windows/_rules.nix {
    inherit lib;
    session = "niri";
  };
  dimension = value: if builtins.isFloat value then { proportion = value; } else { fixed = value; };
in
{
  den.aspects.desktop.sessions.niri.homeManager =
    { desktop-window-settings, ... }:
    let
      inherit (windowRules desktop-window-settings) rules native;
    in
    {
      wayland.windowManager.niri.settings._children = [
        {
          window-rule._children = [
            { match._props.is-floating = true; }
            { shadow.on = { }; }
          ];
        }
        {
          window-rule._children = [
            {
              draw-border-with-background = false;
              clip-to-geometry = true;
            }
          ];
        }
        {
          window-rule._children = [
            { match._props.title = "^Picture(-| )in(-| )[Pp]icture$"; }
            { open-floating = true; }
          ];
        }
      ]
      ++ map (rule: {
        window-rule._children = [
          { match._props = rule.match; }
          (
            (rule.effects or { })
            // lib.optionalAttrs (rule ? floating) { open-floating = rule.floating; }
            // lib.optionalAttrs (rule ? workspace) { open-on-workspace = toString rule.workspace; }
            // lib.optionalAttrs (rule ? size) {
              default-column-width = dimension rule.size.width;
              default-window-height = dimension rule.size.height;
            }
          )
        ];
      }) rules
      ++ native;
    };
}
