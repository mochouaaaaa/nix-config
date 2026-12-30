{ inputs, ... }:
{
  den.aspects = {
    desktop.sessions.umbriel = {

      nixos = { lib, ... }: {
        imports = [ inputs.umbriel.nixosModules.default ];

        programs.umbriel.enable = true;
        xdg.portal.config.umbriel = {
          default = lib.mkDefault [
            "umbriel"
            "gtk"
          ];
          "org.freedesktop.impl.portal.Secret" = "oo7-portal";
        };
      };
    };
  };
}
