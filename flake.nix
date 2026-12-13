{
  description = "Mochou's Nix configuration for NixOS, nix-darwin, and Home Manager";

  # Nix configuration here affects flake evaluation and fetching, not deployed system settings.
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
    # Official NixOS package source, using nixos's unstable branch by default
    # nixpkgs.url = "git+https://gh-proxy.com/https://github.com/nixos/nixpkgs.git?ref=nixpkgs-unstable&shallow=1";
    # nixpkgs-unstable.follows = "nixpkgs";
    # nixpkgs-stable.url = "git+https://gh-proxy.com/https://github.com/nixos/nixpkgs.git?ref=nixos-26.11&shallow=1";
    # nixpkgs-master.url = "git+https://gh-proxy.com/https://github.com/nixos/nixpkgs.git?ref=master&shallow=1";
    # systems.url = "git+https://gh-proxy.com/https://github.com/nix-systems/default.git?shallow=1";
    # flake-parts.url = "git+https://gh-proxy.com/https://github.com/hercules-ci/flake-parts.git?shallow=1";
    # import-tree.url = "git+https://gh-proxy.com/https://github.com/vic/import-tree.git?shallow=1";
    # treefmt-nix.url = "git+https://gh-proxy.com/https://github.com/numtide/treefmt-nix.git?shallow=1";
    # git-hooks-nix.url = "git+https://gh-proxy.com/https://github.com/cachix/git-hooks.nix.git?shallow=1";
    # iets.url = "git+https://gh-proxy.com/https://github.com/numtide/iets.git?shallow=1";
    nixpkgs.url = "git+https://gh-proxy.com/https://github.com/nixos/nixpkgs.git?ref=nixpkgs-unstable&shallow=1";
    nixpkgs-unstable.follows = "nixpkgs";
    nixpkgs-stable.url = "git+https://gh-proxy.com/https://github.com/nixos/nixpkgs.git?ref=nixos-26.11&shallow=1";
    nixpkgs-master.url = "git+https://gh-proxy.com/https://github.com/nixos/nixpkgs.git?ref=master&shallow=1";
    systems.url = "git+https://gh-proxy.com/https://github.com/nix-systems/default.git?shallow=1";
    flake-parts.url = "git+https://gh-proxy.com/https://github.com/hercules-ci/flake-parts.git?shallow=1";
    import-tree.url = "git+https://gh-proxy.com/https://github.com/vic/import-tree.git?shallow=1";
    treefmt-nix.url = "git+https://gh-proxy.com/https://github.com/numtide/treefmt-nix.git?shallow=1";
    git-hooks-nix.url = "git+https://gh-proxy.com/https://github.com/cachix/git-hooks.nix.git?shallow=1";
    iets.url = "git+https://gh-proxy.com/https://github.com/numtide/iets.git?shallow=1";

    # Den uses the Gen hub for schema evaluation; declaring it here keeps its
    # library dependencies in this flake's lock graph instead of fetchTarball.
    gen = {
      url = "github:sini/gen";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.import-tree.follows = "import-tree";
    };
    den.url = "github:denful/den";
    # den.url = "github:denful/den/dfabf0fa2de65cac6cf9e949077b41338bd6b1ec";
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

    # home-manager, used for managing user configuration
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
    nur-packages = {
      url = "github:so1ve/nur-packages/ef49b81595f84a5c73eab7ccf5312d27958ecaac";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    mochou_nur = {
      url = "git+https://gh-proxy.com/https://github.com/mochouaaaaa/nur-packages?shallow=1";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Apple Silicon uses the current nixpkgs and nix-darwin inputs.
    darwin = {
      url = "github:lnl7/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Intel macOS stays on 26.05.
    nixpkgs-darwin.url = "github:NixOS/nixpkgs/nixpkgs-26.05-darwin";
    home-manager-darwin = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };
    nix-darwin = {
      url = "github:lnl7/nix-darwin/nix-darwin-26.05";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };

    mcp-servers-nix.url = "github:natsukium/mcp-servers-nix";

    # for wsl
    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    microvm = {
      url = "github:microvm-nix/microvm.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # for linux
    apple-emoji-font.url = "github:zhdsmy/apple-emoji";
    # spicetify-nix.url = "github:Gerg-L/spicetify-nix";
    # nix-jetbrains-plugins.url = "github:nix-community/nix-jetbrains-plugins";

    # keymap replaced
    xremap-flake.url = "github:xremap/nix-flake";

    preservation = {
      url = "github:nix-community/preservation";
    };

    # generate iso/qcow2/docker/... image from nixos configuration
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
    deploy-rs = {
      url = "github:serokell/deploy-rs";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # flatpak
    nix-flatpak.url = "github:gmodena/nix-flatpak";
    nixpak = {
      url = "github:nixpak/nixpak";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    vicinae-extensions = {
      url = "github:vicinaehq/extensions";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    vscode-extensions = {
      url = "github:nix-community/nix-vscode-extensions";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    hyprland.url = "github:hyprwm/Hyprland/v0.57.2";
    hyprcapture = {
      url = "github:gfhdhytghd/HyprCapture";
      inputs.hyprland.follows = "hyprland";
    };

    luciole.url = "github:noctalia-dev/luciole";

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    nix-cachyos-kernel.url = "git+https://gh-proxy.com/https://github.com/xddxdd/nix-cachyos-kernel.git?ref=release&shallow=1";
    # desktop components
    cosmic-manager = {
      url = "github:HeitorAugustoLN/cosmic-manager";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };

    # kde
    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };

  };

  outputs =
    inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [
        inputs.home-manager.flakeModules.home-manager

        (inputs.import-tree ./modules)
      ];

    };

}
