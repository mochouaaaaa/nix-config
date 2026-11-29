{ den, ... }:
{
  den.aspects = {
    desktop-niri = {
      includes = [
        den.aspects.desktop-shell.provides.noctalia
        den.aspects.desktop-default-apps
      ];

      homeManager = {
        wayland.windowManager.niri.enable = true;
        services.cliphist.enable = true;
      };
    };
  };
}
