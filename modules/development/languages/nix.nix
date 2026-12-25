{ projectRoot, lib, ... }:
let
  flakeExpr = "(builtins.getFlake ${builtins.toJSON (toString projectRoot)})";

  nixdSettings =
    host: pkgs:
    let
      hostPath = lib.concatMapStrings (part: ".${builtins.toJSON part}") host.intoAttr;
      hostExpr = "${flakeExpr}${hostPath}";
      hasHost =
        host.intoAttr != [ ]
        && lib.elem host.class [
          "nixos"
          "darwin"
        ];
    in
    {
      nixpkgs.expr = if hasHost then "${hostExpr}.pkgs" else "import ${pkgs.path} {}";
      formatting.command = [ (lib.getExe pkgs.nixfmt) ];
    }
    // lib.optionalAttrs hasHost {
      options = {
        ${host.class}.expr = "${hostExpr}.options";
        home-manager.expr = "${hostExpr}.options.home-manager.users.type.getSubOptions []";
        flake-parts.expr = ''
          let flake = ${flakeExpr};
          in (flake.debug.options or {}) // (flake.currentSystem.options or {})
        '';
      };
    };

in
{
  den.aspects.development.languages.nix = {
    neovim-settings.languages.nix = {
      enable = true;
      format.type = [ "nixfmt" ];
      lsp.servers = [ "nixd" ];
    };

    homeManager = { pkgs, ... }: {
      home.packages = [ pkgs.nixfmt ];
    };

    includes = [
      ({ host, ... }: {
        homeManager = { pkgs, ... }: {
          programs.vscode.profiles.default.userSettings."nix.serverSettings".nixd = nixdSettings host pkgs;
        };
        neovim-settings = { pkgs, ... }: {
          lsp.servers.nixd = {
            root_markers = lib.mkForce [
              "flake.nix"
              "flake.lock"
              ".git"
            ];
            settings.nixd = nixdSettings host pkgs;
          };
        };
      })
    ];
  };
}
