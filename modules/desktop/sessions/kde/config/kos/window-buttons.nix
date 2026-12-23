{

  den.aspects.desktop.sessions.kde.hjem = { pkgs, ... }: {
    xdg.config.files."kos/window-buttons.json" = {

      generator = (pkgs.formats.json { }).generate "rustfmt";
      value = {
        default = {
          glyphMode = "always";
        };
        independentButtonBackground = true;
      };
    };
  };
}
