{
  den.aspects.desktop.sessions.kde = {
    homeManager =
      {
        config,
        lib,
        osConfig,
        pkgs,
        ...
      }:
      let
        im = config.i18n.inputMethod;
      in
      lib.mkMerge [
        {
          xdg.configFile."kos/inputmethod.json".source = (pkgs.formats.json { }).generate "inputmethod.json" {
            enabled = true;
          };
        }
        (lib.mkIf (im.enable && im.type == "fcitx5" && im.fcitx5.waylandFrontend) {
          # NextKDE registers its panel addon in NixOS, but Home Manager builds Fcitx5.
          i18n.inputMethod.fcitx5.addons = osConfig.i18n.inputMethod.fcitx5.addons;
          programs.plasma.configFile.kwinrc.Wayland.InputMethod =
            "${im.package}/share/applications/fcitx5-wayland-launcher.desktop";
        })
      ];
  };
}
