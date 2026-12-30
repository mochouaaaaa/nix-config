{
  den,
  lib,
  ...
}:
let
  # Exercise the real discovery and option merge, without instantiating a system.
  discovery =
    projectRoot:
    import ../../modules/den {
      inherit lib den;
      inherit projectRoot;
      inputs = { };
      config = { };
    };
  discoverHosts =
    projectRoot:
    (lib.evalModules {
      modules = [
        {
          options.hosts = lib.mkOption { type = lib.types.attrsOf (lib.types.attrsOf lib.types.anything); };
          config.hosts = (discovery projectRoot).den.hosts;
        }
      ];
    }).config.hosts;

  settings =
    aspects:
    let
      schema = import ../../modules/den/settings-type.nix {
        inherit lib;
        den = den // {
          inherit aspects;
        };
      };
    in
    (lib.evalModules { modules = schema.den.schema.host.imports; }).config.settings;
  flag = lib.mkOption {
    type = lib.types.bool;
    default = true;
  };
  rejects = value: !(builtins.tryEval (builtins.deepSeq value true)).success;

  # Use the registered Den classifier but a finite tree, not the host graph.
  select =
    (import ../../modules/den/selectors.nix {
      inherit lib;
      den = den // {
        aspects.group = {
          app.name = "app";
          nested.tool.name = "tool";
          nested.scalar = 42;
          parametric = { host }: { inherit (host) name; };
          selected = { };
          all = { };
          settings = { };
          includes = [ ];
          nixos.payload = { };
          persist.directories = [ ];
        };
      };
    }).den.lib.selectAspects;
  selectGroup =
    args:
    select (
      {
        path = [ "group" ];
        enabled = [ ];
      }
      // args
    );

  # Evaluate only the collectors' data, not the generated scripts or HM modules.
  flatpak =
    apps:
    (
      (import ../../modules/desktop/flatpak.nix {
        inherit lib;
        inputs = { };
      }).den.aspects.desktop.flatpak.homeManager
        {
          inherit lib;
          config = { };
          pkgs = { };
          flatpak-apps = apps;
        }
    ).services.flatpak;
  noctalia =
    (import ../../modules/desktop/shell/noctalia/themes.nix { inherit lib; })
    .den.aspects.desktop.shell.noctalia;
  sessionTemplate =
    session:
    (import (../../modules/desktop/shell/noctalia/desktop + "/${session}.nix"))
    .den.aspects.desktop.shell.noctalia.${session}.noctalia-templates;
  vicinaeModule = import ../../modules/desktop/launcher/vicinae/extensions.nix {
    inputs = {
      nixpkgs.lib = lib;
      vicinae-extensions.packages.test = {
        firefox.name = "published-firefox";
        vicinae-clash.name = "published-clash";
      };
    };
  };
  vicinae = vicinaeModule.den.aspects.desktop.launcher.vicinae;
  firefox =
    (import ../../modules/programs/browsers/firefox/linux.nix)
    .den.aspects.programs.browsers.firefox.vicinae-extensions
      { config.programs.firefox.configPath = "/test/firefox"; };
  extensionType = vicinaeModule.den.attributes.vicinae-extensions.type;
  typedExtension =
    value:
    (lib.evalModules {
      modules = [
        {
          options.extension = lib.mkOption { type = extensionType; };
          config.extension = value;
        }
      ];
    }).config.extension;
  collectVicinae =
    entries:
    (vicinae.homeManager {
      inherit lib;
      pkgs.stdenv.hostPlatform.system = "test";
      config.programs.firefox.configPath = "/test/firefox";
      vicinae-extensions = map typedExtension (lib.flatten entries);
    }).programs.vicinae;
in
{
  inherit
    discoverHosts
    settings
    flag
    rejects
    select
    selectGroup
    flatpak
    noctalia
    sessionTemplate
    vicinaeModule
    vicinae
    firefox
    extensionType
    typedExtension
    collectVicinae
    ;
}
