{
  den.aspects = {
    services.provides.ollama = {
      homeManager = { pkgs, ... }: {
        services.ollama = {
          enable = true;
          package = pkgs.ollama-rocm;
          acceleration = "rocm";
          environmentVariables = {
            HSA_OVERRIDE_GFX_VERSION = "10.3.0";
          };
        };
      };

      nixos = _: { };
    };

    preservation.includes = [
      ({ user }: {
        nixos =
          {
            lib,
            config,
            ...
          }:
          {
            profiles.preservation.users.${user.userName}.directories =
              lib.optionals config.home-manager.users.${user.userName}.services.ollama.enable
                [
                  ".ollama"
                ];
          };
      })
    ];

    darwin.hmDarwin = { lib, pkgs, ... }: {
      services.ollama = {
        enable = lib.mkForce false;
        package = lib.mkForce pkgs.ollama;
      };
    };
  };
}
