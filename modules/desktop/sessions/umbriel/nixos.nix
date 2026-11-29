{
  den.aspects = {
    desktop.sessions.umbriel = {

      nixos = {
        programs.umbriel = {
          enable = true;
        };

        services.gvfs.enable = true;
      };
    };
  };
}
