{ den, ... }:
{
  den.aspects.launcher.provides.vicinae.niri.homeManager =
    {
      host,
      lib,
      ...
    }:
    lib.optionalAttrs (host.hasAspect den.aspects.profiles.desktop.sessions.niri) {
      wayland.windowManager.niri.settings = {
        debug.honor-xdg-activation-with-invalid-serial = { };
        binds = {
          "Mod+SPACE" = {
            _props = {
              allow-inhibiting = false;
              repeat = false;
            };
            spawn-sh = [ "vicinae toggle" ];
          };
          "Mod+P" = {
            _props = {
              allow-inhibiting = false;
              repeat = false;
            };
            spawn-sh = [ "vicinae vicinae://launch/clipboard/history" ];
          };
        };
        _children = [
          {
            layer-rule._children = [
              { match._props.namespace = "vicinae"; }
              {
                place-within-backdrop = true;
                background-effect = {
                  blur = true;
                  xray = false;
                };
              }
            ];
            window-rule._children = [
              { match._props.app-id = "vicinae"; }
              { open-floating = true; }
            ];
          }
        ];
      };
    };
}
