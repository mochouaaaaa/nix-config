{ den, lib, ... }:
let
  nixClass =
    { aspect-chain, ... }:
    den.batteries.forward {
      each = [
        "nixos"
        "darwin"
        "homeManager"
      ];
      fromClass = _: "nix";
      intoClass = lib.id;
      intoPath = _: [
        "nix"
        "settings"
      ];
      fromAspect = _: lib.head aspect-chain;
      adaptArgs = lib.id;
    };

  sharedSettings = {
    max-jobs = "auto";
    cores = 0;
    keep-outputs = true;
    keep-derivations = true;
    keep-going = true;
    builders-use-substitutes = true;
    connect-timeout = 5;
    download-attempts = 3;
    http-connections = 0;
    use-xdg-base-directories = true;
    auto-optimise-store = true;
    accept-flake-config = true;
    experimental-features = [
      "flakes"
      "nix-command"
      "auto-allocate-uids"
      "pipe-operators"
      "ca-derivations"
      "dynamic-derivations"
    ];
    extra-substituters = [
      "https://mirrors.tuna.tsinghua.edu.cn/nix-channels/store"
      "https://mirrors.ustc.edu.cn/nix-channels/store"
      "https://cache.nixos.org"
      "https://nix-community.cachix.org"
    ];
    extra-trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
    trusted-substituters = [
      "https://mirrors.tuna.tsinghua.edu.cn/nix-channels/store?priority=10"
      "https://mirrors.ustc.edu.cn/nix-channels/store?priority=11"
      "https://cache.nixos.org?priority=20"
      "https://nix-community.cachix.org?priority=21"
    ];
    trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
  };

  mkNixConfig = pkgs: userName: {
    package = pkgs.nix;

    nixPath = [ "nixpkgs=${toString pkgs.stable.path}" ];

    registry.nixpkgs.to = {
      type = "path";
      path = toString pkgs.stable.path;
    };

    channel.enable = false;

    gc = {
      automatic = true;
      options = "--delete-older-than 7d";
    };

    # 定期优化 Nix Store
    optimise = {
      automatic = true;
    };

    settings.trusted-users = [ userName ];
  };

in
{
  den.schema.host.includes = [ den.batteries.user-aspects ];
  den.schema.user.includes = [
    nixClass
    den.aspects.nix-config
  ];
  den.schema.home.includes = [ nixClass ];
  den.default.nix = sharedSettings;
  den.default.homeManager =
    {
      lib,
      pkgs,
      osConfig ? null,
      ...
    }:
    {
      nix.package = lib.mkDefault (if osConfig == null then pkgs.nix else osConfig.nix.package);
    };

  den.aspects = {
    lix.nixos = { lib, pkgs, ... }: {
      nix = {
        package = lib.mkForce pkgs.lixPackageSets.git.lix;
        settings = {
          extra-deprecated-features = [
            "or-as-identifier"
            "broken-string-escape"
            "broken-string-indentation"
          ];
          experimental-features = lib.mkForce [
            "flakes"
            "nix-command"
            "auto-allocate-uids"
          ];
        };
      };
    };

    nix-config.includes = [
      ({ user }: {
        nixos =
          {
            lib,
            pkgs,
            ...
          }:
          {
            nix = lib.recursiveUpdate (mkNixConfig pkgs user.userName) {
              optimise.dates = "weekly";
            };
          };

        darwin =
          {
            lib,
            pkgs,
            ...
          }:
          {
            nix = lib.recursiveUpdate (mkNixConfig pkgs user.userName) {
              settings = {
                sandbox = "relaxed";
              }
              // lib.optionalAttrs pkgs.stdenv.hostPlatform.isAarch64 {
                extra-platforms = "x86_64-darwin";
              };
            };
          };

      })
    ];
  };

}
