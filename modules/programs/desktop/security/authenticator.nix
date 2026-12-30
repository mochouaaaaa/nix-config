{
  den.aspects.programs.desktop.security.authenticator = {
    desktop-window-settings = [
      {
        id = "com.belmoussaoui.Authenticator";
        floating = true;
        hyprland.effects.no_screen_share = true;
      }
    ];

    persistHome.directories = [
      {
        directory = ".local/share/authenticator";
        mode = "0755";
      }
      {
        directory = ".local/share/io.ente.auth";
        mode = "0755";
      }
    ];

    hmLinux = { pkgs, ... }: {
      home.packages = [
        pkgs.ente-auth
        pkgs.authenticator
      ];
    };

    darwinApplications.homebrew.casks = [ "ente-auth" ];
  };

}
