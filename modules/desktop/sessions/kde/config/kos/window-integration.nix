{ pkgs, ... }:
{
  den.aspects.desktop.sessions.kde.homeManager = {
    xdg.configFile."kos/window-integration.json".source =
      (pkgs.formats.json { }).generate "window-integration.json"
        {
          originalDecoration = "org.kde.breeze";
          originaTheme = "Breeze";
        };
  };
}
