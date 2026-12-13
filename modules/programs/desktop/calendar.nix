{
  den.aspects.programs.desktop.calendar = {
    persistHome.directories = [
      ".local/share/calendars"
      ".local/share/vdirsyncer"
    ];

    hmLinux = {
      accounts.calendar = {
        basePath = ".local/share/calendars";

        accounts.icloud = {
          primary = true;

          remote = {
            type = "caldav";
            url = "https://caldav.icloud.com/";
            userName = "nn.mochou+apple@gmail.com";
            # remote.passwordCommand is injected by security.sops.homeManager
            # from the home/caldav_icloud secret.
          };

          vdirsyncer = {
            enable = true;
            collections = [
              "from a"
              "from b"
            ];
          };

          khal.enable = true;
        };
      };

      programs.vdirsyncer.enable = true;
      programs.khal.enable = true;
    };
  };
}
