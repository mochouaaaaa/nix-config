_: {
  den.aspects = {
    services.ollama = {
      hmLinux =
        { pkgs, lib, ... }:
        {
          services.ollama = {
            enable = true;
            package = lib.mkDefault pkgs.ollama;
            acceleration = lib.mkDefault false;
          };
        };

      persistHome.directories = [ ".ollama" ];
    };
  };
}
