{
  description = "Mochou's NixOS and Darwin configurations";

  nixConfig = {
    extra-substituters = [
      "https://mirrors.tuna.tsinghua.edu.cn/nix-channels/store?priority=10"
      "https://mirrors.ustc.edu.cn/nix-channels/store?priority=11"
      "https://cache.nixos.org?priority=20"
      "https://nix-community.cachix.org?priority=21"
      "https://cache.lantian.pub/lantian"
      "https://noctalia.cachix.org"
      "https://cache.numtide.com"
    ];
    extra-trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
    ];
  };

  inputs = {
    # Official NixOS package source, using nixos's unstable branch by default
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    systems.url = "github:nix-systems/default";
    flake-parts.url = "github:hercules-ci/flake-parts";
    import-tree.url = "github:vic/import-tree";
    treefmt-nix.url = "github:numtide/treefmt-nix";
    git-hooks-nix.url = "github:cachix/git-hooks.nix";
    iets.url = "github:numtide/iets";

    # Let Den use the matching gen libraries it pins.
    den.url = "github:denful/den";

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
    nvf = {
      url = "github:notashelf/nvf";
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

    linux = {
      url = "path:./flakes/linux";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    darwin = {
      url = "path:./flakes/darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{
      self,
      linux,
      darwin,
      ...
    }:
    let
      # Keep the existing module input names, including darwin for nix-darwin.
      moduleInputs =
        linux.inputs
        // darwin.inputs
        // (removeAttrs inputs [
          "linux"
          "darwin"
        ])
        // {
          deploy-rs-linux = linux.inputs.deploy-rs;
          deploy-rs-darwin = darwin.inputs.deploy-rs;
          inherit self;
        };
    in
    inputs.flake-parts.lib.mkFlake { inputs = moduleInputs; } {
      systems = linux.systems ++ darwin.systems;
      _module.args.projectRoot = ./.;
      imports = [
        (inputs.import-tree ./modules)
      ];
    };
}
