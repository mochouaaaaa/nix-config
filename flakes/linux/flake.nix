{
  description = "Mochou's linux Nix configuration";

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

  inputs = {
    source.url = "path:../..";

    nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-26.11";
    nixpkgs-master.url = "github:nixos/nixpkgs/master";

    nur-packages = {
      url = "github:so1ve/nur-packages/ef49b81595f84a5c73eab7ccf5312d27958ecaac";
      inputs.nixpkgs.follows = "source/nixpkgs";
    };
    mochou_nur = {
      url = "git+https://gh-proxy.com/https://github.com/mochouaaaaa/nur-packages?shallow=1";
      inputs.nixpkgs.follows = "source/nixpkgs";
    };
    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL/main";
      inputs.nixpkgs.follows = "source/nixpkgs";
    };
    microvm = {
      url = "github:microvm-nix/microvm.nix";
      inputs.nixpkgs.follows = "source/nixpkgs";
    };
    apple-emoji-font.url = "github:zhdsmy/apple-emoji";
    xremap-flake.url = "github:xremap/nix-flake";
    preservation.url = "github:nix-community/preservation";
    nixos-generators = {
      url = "github:nix-community/nixos-generators";
      inputs.nixpkgs.follows = "source/nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko/348768c1b765fa1b781e72f46e133c6dad1af597";
      inputs.nixpkgs.follows = "source/nixpkgs";
    };
    nixos-anywhere = {
      url = "github:nix-community/nixos-anywhere";
      inputs.nixpkgs.follows = "source/nixpkgs";
    };
    nix-flatpak.url = "github:gmodena/nix-flatpak";
    nixpak = {
      url = "github:nixpak/nixpak";
      inputs.nixpkgs.follows = "source/nixpkgs";
    };
    vicinae-extensions = {
      url = "github:vicinaehq/extensions";
      inputs.nixpkgs.follows = "source/nixpkgs";
    };
    hyprland.url = "git+https://gh-proxy.com/https://github.com/hyprwm/Hyprland.git?rev=11cbc6c577b84ffb1edf4df3fc5b6128c3ae6947&shallow=1";
    hyprcapture = {
      url = "github:gfhdhytghd/HyprCapture";
      inputs.hyprland.follows = "hyprland";
    };
    luciole.url = "git+https://gh-proxy.com/https://github.com/noctalia-dev/luciole.git?shallow=1";
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "source/nixpkgs";
      inputs.home-manager.follows = "source/home-manager";
    };
    nix-cachyos-kernel.url = "git+https://gh-proxy.com/https://github.com/xddxdd/nix-cachyos-kernel.git?ref=release&shallow=1";
    cosmic-manager = {
      url = "github:HeitorAugustoLN/cosmic-manager";
      inputs.nixpkgs.follows = "source/nixpkgs";
      inputs.home-manager.follows = "source/home-manager";
    };
    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "source/nixpkgs";
      inputs.home-manager.follows = "source/home-manager";
    };
  };

  outputs =
    inputs@{ source, ... }:
    source.lib.mkPlatformFlake {
      platformInputs = builtins.removeAttrs inputs [ "source" ];
      platform = "linux";
    };
}
