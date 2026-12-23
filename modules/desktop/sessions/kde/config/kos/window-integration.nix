{

  den.aspects.desktop.sessions.kde.hjem = { pkgs, ... }: {
    xdg.config.files."kos/window-integration.json" = {

      generator = (pkgs.formats.json { }).generate "rustfmt";
      value = {
        originalDecoration = "org.kde.breeze";
        originaTheme = "Breeze";
      };
    };
  };
}
