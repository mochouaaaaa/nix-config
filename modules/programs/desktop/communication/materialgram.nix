{
  den.aspects.programs.desktop.communication.materialgram = {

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
