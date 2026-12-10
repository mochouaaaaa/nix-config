{
  den.aspects.programs.desktop.security.authenticator = {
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
