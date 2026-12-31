{
  den,
  inputs,
  lib,
  ...
}:
{
  flake-file.inputs.treefmt-nix = {
    url = "github:numtide/treefmt-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };
  flake-file.inputs.git-hooks-nix.url = "github:cachix/git-hooks.nix";

  imports = [
    inputs.treefmt-nix.flakeModule
    inputs.git-hooks-nix.flakeModule
  ];

  den.aspects.formatter = {
    treefmt = {
      projectRootFile = "flake.nix";

      programs.nixfmt.enable = true;
      programs.deadnix.enable = true;
      programs.statix.enable = true;

      settings.global = {
        "no-cache" = true;
        excludes = [
          ".git/**"
          ".direnv/**"
          "result"
          "result/**"
          "flake.lock"
          "secrets/**"
        ];
      };
    };

    pre-commit =
      { config, ... }:
      {
        settings.hooks.treefmt = {
          enable = true;
          name = "treefmt";
          entry = "${lib.getExe config.treefmt.build.wrapper} --no-cache";
          language = "system";
          pass_filenames = true;
          files = "\\.nix$";
        };
      };
  };

  den.schema.flake-parts.includes = [
    den.aspects.formatter
  ];
}
