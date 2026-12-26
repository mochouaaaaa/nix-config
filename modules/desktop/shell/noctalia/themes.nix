{
  den.quirks.noctalia-templates.description = "Noctalia templates provided by enabled applications.";

  den.aspects.desktop.shell.noctalia = {
    noctalia-templates = {
      builtin_ids = [
        "gtk3"
        "gtk4"
        "kcolorscheme"
        "qt"
      ];
      community_ids = [
        "feishin"
        "spicetify"
        "pywalfox"
        "telegram"
        "steam"
        "fcitx5"
      ];
      homeManager = {
        programs.helix.settings.theme = "noctalia";

        programs.zed-editor.userSettings = {
          theme = {
            light = "Noctalia Light";
            dark = "Noctalia Dark";
          };
        };
      };
    };

    homeManager =
      {
        lib,
        noctalia-templates,
        ...
      }:
      let
        # Sessions and applications contribute IDs. Only this module writes
        # theme.templates; optional HM modules stay opaque until imported.
        ids = key: lib.unique (lib.concatMap (template: template.${key} or [ ]) noctalia-templates);
      in
      {
        imports = lib.catAttrs "homeManager" noctalia-templates;

        programs.noctalia = {
          settings = {
            theme = {
              custom_palette = "summer-scene-light-fs";
              mode = "auto";
              pure_black_dark = true;
              source = "wallpaper";
              wallpaper_scheme = "m3-fruit-salad";
              templates = {
                builtin_ids = ids "builtin_ids";
                community_ids = ids "community_ids";
              };
            };
          };
        };
      };
  };
}
