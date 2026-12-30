{ pkgs, ... }:
{
  den.aspects.desktop.sessions.kde.homeManager = {
    xdg.configFile."kos/window-buttons.json".source =
      (pkgs.formats.json { }).generate "window-buttons.json"
        {
          default = {
            glyphMode = "always";
          };
          independentButtonBackground = true;
        };
  };
}
