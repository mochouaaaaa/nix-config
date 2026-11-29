{
  hostMetadata,
  lib,
  ...
}:

let
  inherit (lib) types;

  hostType = types.submodule {
    options = {
      username = lib.mkOption {
        type = types.str;
        readOnly = true;
        description = "Username parsed from the Host directory name.";
      };

      hostName = lib.mkOption {
        type = types.str;
        readOnly = true;
        description = "Hostname parsed from the Host directory name.";
      };

      system = lib.mkOption {
        type = types.str;
        description = "Target system platform, such as x86_64-linux.";
      };

      "system-input" = lib.mkOption {
        type = types.nullOr types.str;
        default = "nixpkgs";
        description = "Flake input providing the NixOS or nix-darwin system constructor.";
      };

      "home-manager-input" = lib.mkOption {
        type = types.str;
        description = "Flake input providing the Home Manager module and library.";
      };

      "home-manager-nixpkgs" = lib.mkOption {
        type = types.nullOr types.str;
        default = null;
        description = "Optional Flake input providing an independent Home Manager package set; null inherits the system package set.";
      };

      "nixos-wsl-input" = lib.mkOption {
        type = types.nullOr types.str;
        default = "nixos-wsl";
        description = "Flake input providing the NixOS-WSL module.";
      };

      nixosWsl = lib.mkOption {
        type = types.bool;
        default = false;
        description = "Whether this NixOS Host uses NixOS-WSL.";
      };
    };
  };
in
{
  options.hosts = lib.mkOption {
    type = types.attrsOf hostType;
    readOnly = true;
    description = "Host metadata loaded once from hosts/*/nixpkgs.json in flake.nix.";
  };

  config.hosts = hostMetadata;
}
