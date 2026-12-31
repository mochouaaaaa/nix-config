{ den, inputs, ... }:
{
  flake-file.inputs.umbriel = {
    url = "github:noctalia-dev/umbriel/cachix";
  };

  den.aspects = {
    desktop.sessions.umbriel = {
      includes = [
        den.aspects.binary-caches.noctalia
        den.aspects.desktop.portal.gtk
        den.aspects.desktop.luciole
      ];
      desktop-window-settings = [
        {
          id = "dev.noctalia.UmbrielSharePicker";
          floating = true;
        }
      ];

      homeManager = {
        imports = [ inputs.umbriel.homeModules.default ];
        programs.umbriel = {
          enable = true;
          package = null; # Installed by the NixOS module.
        };
      };
    };
  };
}
