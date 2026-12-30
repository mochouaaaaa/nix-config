{ pkgs, ... }:
{
  den.aspects.desktop.sessions.kde.homeManager = {
    xdg.configFile."kos/window-appearance.json".source =
      (pkgs.formats.json { }).generate "window-appearance.json"
        {
          defaults = {
            corners = {
              radius = 12;
            };
            shadow = {
              enabled = true;
            };
            states = {
              maximized = "square";
            };
          };
          enabled = true;
          revision = 22;
        };
  };
}
