{
  den.aspects.communication.provides.materialgram = {

    persistHome.directories = [
      ".local/share/materialgram"
      ".local/share/TelegramDesktop"
    ];

    homeManager =
      {
        pkgs,
        ...
      }:
      {
        home.packages = [
          pkgs.materialgram
        ];
      };
  };

}
