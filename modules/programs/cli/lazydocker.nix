{
  den.aspects = {
    programs.cli.lazydocker = {
      "noctalia-templates" = {
        community_ids = [ "lazydocker" ];
      };

      homeManager =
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
  };
}
