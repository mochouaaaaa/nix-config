{ den, ... }:
{
  den.aspects.desktop.sessions.niri = {
    includes = [
      den.aspects.desktop.portal.gtk
      den.aspects.desktop.uwsm
      den.aspects.desktop.default-apps
      den.aspects.desktop.luciole
      den.aspects.desktop.mission-center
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
