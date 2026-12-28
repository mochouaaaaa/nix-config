{ inputs, ... }: {
  den.aspects.programs.cli.iets = {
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
