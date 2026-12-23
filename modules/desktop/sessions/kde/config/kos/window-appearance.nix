{

  den.aspects.desktop.sessions.kde.hjem = { pkgs, ... }: {
    xdg.config.files."kos/window-appearance.json" = {

      generator = (pkgs.formats.json { }).generate "rustfmt";
      value = {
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
  };
}
