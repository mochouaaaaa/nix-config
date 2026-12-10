{ den, inputs, ... }:
{
  den.aspects = {
    desktop.sessions.umbriel = {
      includes = [
        den.aspects.desktop.shell.noctalia
        den.aspects.desktop.shell.noctalia.umbriel
        den.aspects.programs.input-methods.xremap.umbriel
      ];

      homeManager = {
        imports = [
          inputs.luciole.homeModules.default
        ];

        programs.luciole = {
          enable = true;
          settings = {
            browser = {
              view_mode = "grid";
              show_hidden = false;
              background_opacity = 0.78;
              chooser_show_preview = true;
              terminal_command = "kitty";
            };
          };
        };
      };
    };
  };
}
