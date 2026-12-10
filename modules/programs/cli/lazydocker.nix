{
  den.aspects = {
    programs.cli.lazydocker.homeManager =
      { pkgs, ... }:
      {

        programs.lazydocker = {
          enable = true;
          settings = { };
        };

        home.packages = [
          # docker
          pkgs.dockerfile-language-server
          pkgs.docker-compose-language-service
        ];

      };
  };
}
