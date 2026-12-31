{ den, inputs, ... }:
let
  sopsConfig = configHome: {
    defaultSopsFile = ./secrets.yaml;
    age.keyFile = "${configHome}/sops/age/keys.txt";
    age.generateKey = false;
  };

  systemModule = sopsModule: { config, host, ... }: {
    imports = [ sopsModule ];
    sops = sopsConfig config.home-manager.users.${host.primaryUser}.xdg.configHome;
  };
in
{
  flake-file.inputs.sops-nix = {
    url = "github:Mic92/sops-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.aspects.security.sops = {
    includes = [ den.aspects.security.sops.collect ];

    nixos = systemModule inputs.sops-nix.nixosModules.sops;
    darwin = systemModule inputs.sops-nix.darwinModules.sops;
    homeManager = { config, ... }: {
      imports = [ inputs.sops-nix.homeManagerModules.sops ];
      sops = sopsConfig config.xdg.configHome;
    };

    persistHome.directories = [
      {
        directory = ".config/sops/age";
        mode = "0700";
      }
    ];
  };

  perSystem = { pkgs, ... }: {
    packages.sops = pkgs.sops;
  };
}
