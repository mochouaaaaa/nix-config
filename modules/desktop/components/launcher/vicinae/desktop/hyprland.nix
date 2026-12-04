{ den, ... }:
{
  den.aspects.launcher.provides.vicinae.hyprland.homeManager =
    {
      host,
      lib,
      ...
    }:
    lib.optionalAttrs (host.hasAspect den.aspects.profiles.desktop.sessions.hyprland) {
      wayland.windowManager.hyprland = {
        settings.bind = [
          {
            _args = [
              "SUPER + SPACE"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd(\"vicinae toggle\")")
            ];
          }
          {
            _args = [
              "SUPER + P"
              (lib.generators.mkLuaInline "hl.dsp.exec_cmd(\"vicinae vicinae://launch/clipboard/history\")")
            ];
          }
        ];

        extraConfig = ''
          hl.layer_rule {
            name = "vicinae",
            match = {
              namespace = "vicinae",
            },
            blur = true,
            ignore_alpha = 0,
          }
        '';
      };
    };
}
