{
  den.aspects.communication.provides.discord = {

    persistHome.directories = [ ".config/vesktop" ];

    homeManager =
      {
        pkgs,
        ...
      }:
      {

        programs.discord = {
          enable = true;
          package = pkgs.vencord;
        };

        programs.vesktop.enable = true;

      };
  };

}
