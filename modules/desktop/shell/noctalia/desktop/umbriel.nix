{
  den.aspects.desktop.shell.noctalia.umbriel = {

    tests = { homeConfig, ... }: {
      test-umbriel-template = {
        expr = builtins.elem "umbriel" homeConfig.programs.noctalia.settings.theme.templates.builtin_ids;
        expected = true;
      };
    };

    noctalia-templates.builtin_ids = [ "umbriel" ];

    homeManager =
      {
        config,
        mylib,
        ...
      }:
      {
        programs.noctalia = mylib.mkForceRecursive {
          systemd.enable = false;
          settings = {
            bar.widgets = {
              radius = 0;
            };

            shell = {
              umbriel_audio_provider_enabled = true;
              umbriel_overview_close_on_launch_enabled = true;
              umbriel_overview_type_to_launch_enabled = false;
            };
          };
        };
        programs.umbriel.settings = {
          keybinds = {
            "Mod+Comma" = "spawn noctalia msg settings-toggle";
            "Mod+Ctrl+a" = "spawn noctalia msg screenshot-region";
          };

          include.optional.files = [ "${config.xdg.configHome}/umbriel/noctalia.toml" ];
          general = {
            autostart = [ "noctalia" ];
          };
          layer_rule = [
            {
              match.namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|widgets|window-switcher)$";
              blur = true;
              blur_ignore_alpha = 0.5;
              blur_popups = true;
              blur_optimized = false;
            }
            {
              match.namespace = "^noctalia-(bar-[^\"]+|notification|dock|panel|attached-panel|osd)$";
              blur = true;
              blur_ignore_alpha = 0.6;
              blur_optimized = false;
            }
          ];
        };
      };
  };
}
