{
  den.aspects = {

    display-managers.provides.noctalia = {

      persist.directories = [ "/var/lib/noctalia-greeter" ];

      nixos =
        { lib, pkgs, ... }:
        {
          services.displayManager = {
            gdm.enable = lib.mkForce false;
            noctalia-greeter = {
              enable = true;
              cursorTheme = {
                name = "Bibata-Modern-Ice";
                package = pkgs.bibata-cursors;
              };
              settings = {
                cursor = {
                  theme = "Bibata-Modern-Ice";
                  size = 24;
                  path = "${pkgs.bibata-cursors}/share/icons";
                };
                keyboard.layout = "us";
              };
            };
          };
        };
    };

  };
}
