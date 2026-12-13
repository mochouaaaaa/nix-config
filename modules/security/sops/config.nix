{ inputs, ... }:
{
  den.aspects.security.sops = {
    nixos.imports = [ inputs.sops-nix.nixosModules.sops ];
    darwin.imports = [ inputs.sops-nix.darwinModules.sops ];
    homeManager.imports = [ inputs.sops-nix.homeManagerModules.sops ];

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
