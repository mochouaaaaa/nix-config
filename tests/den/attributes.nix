{ den, lib, ... }:
let
  common = import ./_common.nix { inherit den lib; };
  inherit (common) rejects typedExtension;
  rejectsType =
    type: value:
    rejects
      (lib.evalModules {
        modules = [
          {
            options.value = lib.mkOption { inherit type; };
            config.value = value;
          }
        ];
      }).config.value;
  cacheType =
    (import ../../modules/hosts/nix/config.nix {
      inherit den lib;
      inputs = { };
      inputsFor = _: { };
    }).den.attributes.nix-caches.type;
  preservation = import ../../modules/preservation/collect.nix { inherit lib; };
  flatpakModule = import ../../modules/desktop/flatpak.nix {
    inherit lib;
    inputs = { };
  };
  xremapModule = import ../../modules/programs/input-methods/xremap/config.nix {
    inherit lib;
    inputs = { };
  };
  noctaliaModule = import ../../modules/desktop/shell/noctalia/themes.nix { inherit lib; };
  windowsModule = import ../../modules/desktop/windows/default.nix { inherit lib; };
  sopsModule = import ../../modules/security/sops/collect.nix { inherit lib; };
  developmentModule = import ../../modules/development/default.nix {
    inherit lib;
    den = {
      lib = {
        defaultLanguages = [ ];
        selectAspects = _: [ ];
      };
      aspects.development.editors = {
        vscode = { };
        jetbrains = { };
      };
    };
  };
  geckoModule = import ../../modules/programs/browsers/gecko.nix {
    inherit lib;
    den.aspects.programs.browsers = {
      gecko-defaults = { };
      gecko-extensions = { };
    };
  };
  attrType = module: name: (builtins.getAttr name module.den.attributes).type;
in
{
  cacheAcceptsMirrorWithoutKey = !(rejectsType cacheType { url = "https://cache.example.org"; });

  typedAttributesRejectInvalidValues = lib.all (test: test) [
    (rejectsType cacheType { publicKey = "example"; })
    (rejectsType cacheType {
      url = "https://cache.example.org";
      publicKey = "";
    })
    (rejectsType (attrType preservation "persist") { directories = [ 7 ]; })
    (rejectsType (attrType preservation "persistHome") { files = "bad"; })
    (rejectsType (attrType flatpakModule "flatpak-apps") [ ])
    (rejectsType (attrType xremapModule "xremap-shortcuts") { "SUPER-c" = 1; })
    (rejectsType (attrType noctaliaModule "noctalia-templates") { builtin_ids = [ false ]; })
    (rejectsType (attrType windowsModule "desktop-window-settings") [ ])
    (rejectsType (attrType geckoModule "gecko-profile") [ ])
    (rejectsType (attrType sopsModule "sopsNixos") { module = "bad"; })
    (rejectsType (attrType sopsModule "sopsDarwin") { module = "bad"; })
    (rejectsType (attrType sopsModule "sopsHome") { module = "bad"; })
    (rejectsType (attrType sopsModule "sopsHmLinux") { module = "bad"; })
    (rejectsType (attrType developmentModule "vscode-extensions") "bad")
    (rejectsType (attrType developmentModule "vscode-settings") [ ])
    (rejectsType (attrType developmentModule "emacs-settings") [ ])
    (rejectsType (attrType developmentModule "neovim-settings") [ ])
    (rejectsType (attrType developmentModule "neovim-plugins") { plugin = "bad"; })
    (rejectsType (attrType developmentModule "jetbrains-pkgs") "bad")
  ];

  vicinaeTypedDefaults =
    typedExtension {
      name = "firefox";
      author = "knoopx";
    } == {
      name = "firefox";
      author = "knoopx";
      settings = null;
    };

  vicinaeTypedSettings =
    (typedExtension {
      name = "firefox";
      author = "knoopx";
      settings.preferences.profile_dir = "/test/firefox";
    }).settings == {
      preferences.profile_dir = "/test/firefox";
    };

  vicinaeTypedRejectsBadName = rejects (typedExtension {
    name = 7;
    author = "knoopx";
  });

  vicinaeTypedRequiresAuthor = rejects (typedExtension {
    name = "firefox";
  });
}
