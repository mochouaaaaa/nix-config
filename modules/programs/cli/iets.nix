{ inputs, ... }: {
  flake-file.inputs.iets.url = "github:numtide/iets";

  den.aspects.programs.cli.iets = {
    nix-caches = {
      url = "https://cache.numtide.com";
      publicKey = "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g=";
    };

    persistHome.directories = [ ".cache/iets" ];

    nixos = {
      imports = [ inputs.iets.nixosModules.default ];

      iets.classic.enable = true;
    };

    hmLinux = { lib, ... }: {
      programs.direnv = {
        nix-direnv.enable = lib.mkForce false;
        stdlib = builtins.readFile "${inputs.iets}/nix/direnvrc";
      };
    };
  };
}
