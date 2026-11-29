{
  den.aspects = {
    desktop-umbriel = {

      nixos = {
        programs.umbriel = {
          enable = true;
        };

        services.gvfs.enable = true;
      };
    };
  };
}
