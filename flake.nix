{
  description = "Shared source for Mochou's platform-specific Nix flakes";

  inputs = {
    # Official NixOS package source, using nixos's unstable branch by default
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    nixpkgs-unstable.follows = "nixpkgs";
    systems.url = "github:nix-systems/default";
    flake-parts.url = "github:hercules-ci/flake-parts";
    import-tree.url = "github:vic/import-tree";
    treefmt-nix.url = "github:numtide/treefmt-nix";
    git-hooks-nix.url = "github:cachix/git-hooks.nix";
    iets.url = "github:numtide/iets";

    gen = {
      url = "github:sini/gen";
      inputs.import-tree.follows = "import-tree";
    };
    den.url = "github:denful/den";
    gen-scope.follows = "gen/gen-scope";
    gen-merge.follows = "gen/gen-merge";
    gen-aspects.follows = "gen/gen-aspects";

    nix-effects = {
      url = "github:denful/nix-effects/c3c68a45deb892d028711eeff8b80937e30a90dd";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dotfiles = {
      url = "git+https://gh-proxy.com/https://github.com/mochouaaaaa/dotfile.git?ref=master&shallow=1";
      flake = false;
    };
    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    mcp-servers-nix.url = "github:natsukium/mcp-servers-nix";
    vscode-extensions = {
      url = "github:nix-community/nix-vscode-extensions";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    deploy-rs = {
      url = "github:serokell/deploy-rs";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{ self, ... }:
    {
      lib.mkPlatformFlake =
        { platformInputs, platform }:
        let
          allInputs = (removeAttrs inputs [ "self" ]) // platformInputs;
        in
        allInputs.flake-parts.lib.mkFlake { inputs = allInputs; } {
          imports = [
            {
              _module.args = {
                inherit platform;
                projectRoot = self.outPath;
              };
            }
            allInputs.home-manager.flakeModules.home-manager
            (inputs.import-tree (self.outPath + "/modules"))
          ];
        };
    };
}
