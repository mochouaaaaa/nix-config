{
  description = "Mochou's Linux Nix configuration";

  inputs = {
    # The root flake supplies the shared inputs via follows.
    nixpkgs = { };
    home-manager = { };

    nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-26.11";

    nur-packages = {
      url = "github:so1ve/nur-packages/ef49b81595f84a5c73eab7ccf5312d27958ecaac";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    mochou_nur = {
      url = "git+https://gh-proxy.com/https://github.com/mochouaaaaa/nur-packages?shallow=1";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    microvm = {
      url = "github:microvm-nix/microvm.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    apple-emoji-font.url = "github:zhdsmy/apple-emoji";
    xremap-flake.url = "github:xremap/nix-flake";
    preservation.url = "github:nix-community/preservation";
    nixos-generators = {
      url = "github:nix-community/nixos-generators";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko/348768c1b765fa1b781e72f46e133c6dad1af597";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-anywhere = {
      url = "github:nix-community/nixos-anywhere";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";
    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    vicinae-extensions = {
      url = "github:vicinaehq/extensions";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hyprland.url = "git+https://gh-proxy.com/https://github.com/hyprwm/Hyprland.git?rev=11cbc6c577b84ffb1edf4df3fc5b6128c3ae6947&shallow=1";
    hyprcapture = {
      url = "github:gfhdhytghd/HyprCapture";
      inputs.hyprland.follows = "hyprland";
    };
    umbriel = {
      url = "git+https://gh-proxy.com/https://github.com/noctalia-dev/umbriel.git?ref=refs/tags/v1.1.0&shallow=1";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    luciole.url = "git+https://gh-proxy.com/https://github.com/noctalia-dev/luciole.git?shallow=1";
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    nix-cachyos-kernel.url = "git+https://gh-proxy.com/https://github.com/xddxdd/nix-cachyos-kernel.git?ref=release&shallow=1";
    nextkde = {
      url = "github:NextKde/NextKde?ref=main";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = _: {
    systems = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
}
