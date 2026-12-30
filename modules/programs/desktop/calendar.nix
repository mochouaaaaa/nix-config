{
  den.aspects.programs.desktop.calendar = {
    persistHome.directories = [
      ".local/share/calendars"
      ".local/share/vdirsyncer"
    ];

    sopsHmLinux.module = { config, pkgs, ... }: {
      sops.secrets.caldav_icloud.key = "home/caldav_icloud";
      accounts.calendar.accounts.icloud.remote.passwordCommand = [
        "${pkgs.coreutils}/bin/cat"
        config.sops.secrets.caldav_icloud.path
      ];
    };

    hmLinux = {
      accounts.calendar = {
        basePath = ".local/share/calendars";

        accounts.icloud = {
          primary = true;

          remote = {
            type = "caldav";
            url = "https://caldav.icloud.com/";
            userName = "nn.mochou+apple@gmail.com";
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
