{ inputs, lib, ... }:
let
  inherit (lib) types;
in
{
  flake-file.inputs.xremap-flake.url = "github:xremap/nix-flake";

  den.attributes.xremap-shortcuts = {
    description = "Global xremap key remaps contributed by enabled aspects.";
    type = types.attrsOf types.str;
  };

  den.aspects.programs.input-methods.xremap = {

    nixos = { user, ... }: {
      hardware.uinput.enable = true;
      users.users.${user.userName}.extraGroups = [
        "input"
        "uinput"
      ];
    };

    homeManager =
      {
        lib,
        xremap-shortcuts,
        config,
        ...
      }:
      {
        imports = [
          inputs.xremap-flake.homeManagerModules.default
        ];

        config = {

          services.xremap = {
            enable = true;
            watch = true;
            withWlroots = config.wayland.windowManager.hyprland.enable or false;
            withNiri = config.wayland.windowManager.niri.enable or false;
            withHypr = false;

            config = {
              modmap = [
                {
                  name = "Global";
                  remap = {
                    "CapsLock" = "Esc";
                    "Esc" = "CapsLock";
                  };
                }
              ];
              keymap =
                let
                  base-keymap = {
                    "SUPER-c" = "C-c";
                    "SUPER-v" = "C-v";
                    "SUPER-x" = "C-x";
                    "SUPER-a" = "C-a";
                    "SUPER-z" = "C-z";
                  };
                in
                [
                  {
                    name = "Replace Super/Command With Ctrl";
                    exact_match = true;
                    application.only = [
                      "chromium"
                      "io.github.kukuruzka165.materialgram"
                    ];
                    remap = base-keymap;
                  }
                  {
                    name = "Chromium Replace Super/Command With Ctrl";
                    exact_match = true;
                    application.only = [
                      "chromium"
                      "chromium-browser"
                    ];
                    remap = {
                      "SUPER-r" = "C-r";
                      "SUPER-f" = "C-f";
                      "SUPER-w" = "C-w";
                      "SUPER-t" = "C-t";
                    };
                  }
                ]
                ++ (lib.optionals (xremap-shortcuts != [ ]) [
                  {
                    name = "Shortcuts";
                    exact_match = true;
                    remap = lib.mkMerge xremap-shortcuts;
                  }
                ]);
            };
          };
        };
      };
  };

}
