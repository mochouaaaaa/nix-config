{ inputs, ... }:
let
  inherit (inputs.nixpkgs.lib) mkOption types;
  extensionType = types.submodule {
    options = {
      name = mkOption {
        type = types.str;
        description = "Attribute name exported by the Vicinae extensions flake.";
      };
      author = mkOption {
        type = types.str;
        description = "Published Vicinae extension author.";
      };
      settings = mkOption {
        type = types.nullOr (types.attrsOf types.anything);
        default = null;
        description = "Optional provider settings.";
      };
    };
  };
  packagesFor = pkgs: inputs.vicinae-extensions.packages.${pkgs.stdenv.hostPlatform.system};
  # The flake attribute selects a package; Vicinae identifies it by its published name.
  providerId = packages: ext: "@${ext.author}/${packages.${ext.name}.name}";
  github = {
    name = "github";
    author = "knoopx";
  };
  nix = {
    name = "nix";
    author = "knoopx";
  };
in
{
  flake-file.inputs.vicinae-extensions = {
    url = "github:vicinaehq/extensions";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.attributes.vicinae-extensions = {
    description = "Vicinae extensions and provider settings from enabled aspects.";
    type = extensionType;
  };

  den.aspects.desktop.launcher.vicinae = {
    vicinae-extensions = [
      github
      nix
    ];

    homeManager =
      {
        lib,
        pkgs,
        vicinae-extensions,
        ...
      }:
      let
        packages = packagesFor pkgs;
        extensions = lib.flatten vicinae-extensions;
        names = lib.unique (map (ext: ext.name) extensions);
        # Resolve settings against the collecting Home Manager instance.
        provider = ext: {
          ${providerId packages ext} = ext.settings;
        };
      in
      {
        programs.vicinae = {
          extensions = map (name: packages.${name}) names;
          settings.providers = lib.mkMerge (
            map provider (builtins.filter (ext: ext.settings != null) extensions)
          );
        };
      };

    sopsHmLinux.module =
      { config, pkgs, ... }:
      let
        packages = packagesFor pkgs;
        githubToken = config.sops.placeholder.github_token;
      in
      {
        sops.secrets.github_token.key = "home/github_token";
        sops.templates."vicinae-secrets.json".content = builtins.toJSON {
          providers = {
            ${providerId packages github}.preferences.personalAccessToken = githubToken;
            ${providerId packages nix}.preferences.githubToken = githubToken;
          };
        };
        programs.vicinae.settings.imports = [ config.sops.templates."vicinae-secrets.json".path ];
      };
  };
}
