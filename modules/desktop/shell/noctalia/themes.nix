{ den, lib, ... }:
let
  inherit (lib) types;
  template = types.submodule {
    options = {
      builtin_ids = lib.mkOption {
        type = types.listOf types.str;
        default = [ ];
      };
      community_ids = lib.mkOption {
        type = types.listOf types.str;
        default = [ ];
      };
      homeManager = lib.mkOption {
        type = types.nullOr types.deferredModule;
        default = null;
      };
    };
  };
in
{
  den.attributes.noctalia-templates = {
    description = "Noctalia templates provided by enabled applications.";
    type = template;
  };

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
        imports = lib.filter (module: module != null) (lib.catAttrs "homeManager" noctalia-templates);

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

  den.aspects.desktop.shell.noctalia.tests =
    { homeConfig, ... }:
    let
      inherit (den.lib.test) rejects evalAttribute;
      inherit (homeConfig.programs.noctalia.settings.theme) templates;
    in
    {
      test-templateIdsUnique = {
        expr = lib.all (ids: ids == lib.unique ids) [
          templates.builtin_ids
          templates.community_ids
        ];
        expected = true;
      };
      test-templateHomeModule = {
        expr = homeConfig.programs.helix.settings.theme;
        expected = "noctalia";
      };
      test-rejects-noctalia-templates = {
        expr = rejects (
          evalAttribute "noctalia-templates" {
            builtin_ids = [ false ];
          }
        );
        expected = true;
      };
    };
}
