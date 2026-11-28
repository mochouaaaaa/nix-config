{
  flake.aspects = { aspects, ... }: {
    desktop-umbriel = {
      includes = [
        (aspects.desktop-common._.configured { })
      ];

      nixos = {
        programs.umbriel = {
          enable = true;
        };

        services.gvfs.enable = true;
      };
    };
  };
}
