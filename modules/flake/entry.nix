{ inputs, ... }: {
  imports = [ inputs.flake-file.flakeModules.default ];
  _module.args.projectRoot = ../..;
  systems = import inputs.systems;

  flake-file = {
    description = "Mochou's NixOS and Darwin configurations";

    nixConfig = {
      extra-substituters = [
        "https://mirrors.tuna.tsinghua.edu.cn/nix-channels/store?priority=10"
        "https://mirrors.ustc.edu.cn/nix-channels/store?priority=11"
        "https://cache.nixos.org?priority=20"
        "https://nix-community.cachix.org?priority=21"
        "https://cache.lantian.pub/lantian"
      ];
      extra-trusted-public-keys = [
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
      ];
    };

    outputs = "dendritic";
    inputs = {
      nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
      systems.url = "github:nix-systems/default";
      flake-parts = {
        url = "github:hercules-ci/flake-parts";
        inputs.nixpkgs-lib.follows = "nixpkgs";
      };
      import-tree.url = "github:vic/import-tree";
      flake-file.url = "github:denful/flake-file";

      nixos-generators = {
        url = "github:nix-community/nixos-generators";
        inputs.nixpkgs.follows = "nixpkgs";
      };
    };

  };
}
