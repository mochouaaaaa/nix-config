{ den, ... }:
{
  den.aspects.desktop.sessions.niri = {
    includes = [
      den.aspects.desktop.shell.noctalia
      den.aspects.desktop.shell.noctalia.niri
      den.aspects.desktop.launcher.vicinae.niri
      den.aspects.desktop.default-apps
    ];

    homeManager =
      {
        lib,
        osConfig ? null,
        ...
      }:
      lib.mkMerge [
        {
          wayland.windowManager.niri.enable = true;
          services.cliphist.enable = true;
        }
        (lib.mkIf (osConfig != null && osConfig ? programs.niri) {
          wayland.windowManager.niri = {
            package = lib.mkForce osConfig.programs.niri.package;
            systemd.enable = false;
          };
        })
      ];
  };
}
