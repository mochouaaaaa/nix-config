{ den, inputs, ... }:
{
  den.aspects = {
    desktop.sessions.umbriel = {
      includes = [
        den.aspects.desktop.portal.gtk
        den.aspects.desktop.luciole
      ];
      desktop-window-settings = [
        {
          id = "dev.noctalia.UmbrielSharePicker";
          floating = true;
        }
      ];

      hjem = {
        imports = [ inputs.umbriel.hjemModules.default ];
        programs.umbriel = {
          enable = true;
          package = null; # Installed by the NixOS module.
        };
      };
    };
  };
}
