{
  den,
  lib,
  inputs,
  inputsFor,
  ...
}:
let
  mkSettings = nixCaches: {
    extra-substituters = lib.unique (map (cache: cache.url) nixCaches);
    trusted-public-keys = lib.unique (
      builtins.filter (key: key != null) (map (cache: cache.publicKey) nixCaches)
    );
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
  };

  mkNixConfig =
    pkgs: caches:
    let
      nixpkgs =
        if pkgs.stdenv.hostPlatform.isDarwin then
          (inputsFor pkgs.stdenv.hostPlatform.system).nixpkgs
        else
          inputs.nixpkgs-stable;
    in
    {
      package = lib.mkDefault pkgs.nix;
      settings = mkSettings caches;

      nixPath = [ "nixpkgs=${toString nixpkgs}" ];

      registry.nixpkgs.to = {
        type = "path";
        path = toString nixpkgs;
      };

      gc = {
        automatic = true;
        options = "--delete-older-than 7d";
      };

    };

  mkHostConfig =
    pkgs: host: caches:
    lib.recursiveUpdate (mkNixConfig pkgs caches) {
      channel.enable = false;
      optimise.automatic = true;
      settings.trusted-users = [ host.primaryUser ];
    };

in
{
  den.schema.host.includes = [ den.aspects.nix-config ];
  den.schema.user.includes = [ den.aspects.nix-config.home ];
  den.schema.home.includes = [ den.aspects.nix-config.home ];
  den.attributes.nix-caches = {
    description = "Binary caches and optional signing public keys for the selected aspects.";
    type = lib.types.submodule {
      options = {
        url = lib.mkOption { type = lib.types.nonEmptyStr; };
        publicKey = lib.mkOption {
          type = lib.types.nullOr lib.types.nonEmptyStr;
          default = null;
        };
      };
    };
  };

  den.default.nix-caches = [
    {
      url = "https://mirrors.tuna.tsinghua.edu.cn/nix-channels/store?priority=10";
    }
    {
      url = "https://mirrors.ustc.edu.cn/nix-channels/store?priority=11";
    }
    {
      url = "https://cache.nixos.org?priority=20";
      publicKey = "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY=";
    }
    {
      url = "https://nix-community.cachix.org?priority=21";
      publicKey = "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs=";
    }
  ];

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

    nix-config = {
      nixos =
        {
          host,
          nix-caches,
          lib,
          pkgs,
          ...
        }:
        {
          nix = lib.recursiveUpdate (mkHostConfig pkgs host nix-caches) {
            optimise.dates = "weekly";
          };
        };

      darwin =
        {
          host,
          nix-caches,
          lib,
          pkgs,
          ...
        }:
        {
          nix = lib.recursiveUpdate (mkHostConfig pkgs host nix-caches) {
            settings = {
              sandbox = "relaxed";
            }
            // lib.optionalAttrs pkgs.stdenv.hostPlatform.isAarch64 {
              extra-platforms = "x86_64-darwin";
            };
          };
        };

      home.homeManager = { nix-caches, pkgs, ... }: {
        nix = mkNixConfig pkgs nix-caches;
      };
    };
  };
}
