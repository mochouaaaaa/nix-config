{
  den,
  lib,
  projectRoot,
  platform,
  ...
}:
let
  flakePath = projectRoot + "/flakes/${platform}";
  flakeExpr = "(builtins.getFlake ${builtins.toJSON (toString flakePath)})";

  nixdExpressions =
    {
      host ? null,
      homeName ? null,
    }:
    {
      lib,
      osConfig ? null,
      pkgs,
    }:
    let
      hasHost = osConfig != null && host != null && host.intoAttr != [ ];
      hostPath = lib.concatMapStrings (part: ".${builtins.toJSON part}") host.intoAttr;
      hostOptions = if hasHost then "${flakeExpr}${hostPath}.options" else null;
      homeOptions =
        if homeName != null then
          "${flakeExpr}.homeConfigurations.${builtins.toJSON homeName}.options"
        else if hasHost then
          "${hostOptions}.home-manager.users.type.getSubOptions []"
        else
          null;
    in
    {
      inherit hostOptions homeOptions;
      hostClass = if hasHost then host.class else null;
      nixpkgsExpr = if hasHost then "${flakeExpr}${hostPath}.pkgs" else "import ${pkgs.path} {}";
    };

  mkVSCodeNixdConfig =
    context:
    {
      lib,
      osConfig ? null,
      pkgs,
      ...
    }:
    let
      inherit (nixdExpressions context { inherit lib osConfig pkgs; })
        hostClass
        hostOptions
        homeOptions
        nixpkgsExpr
        ;
      nixdSettings = {
        nixpkgs.expr = nixpkgsExpr;
        formatting.command = [ (lib.getExe pkgs.nixfmt) ];
      }
      // lib.optionalAttrs (homeOptions != null) {
        options = {
          "home-manager".expr = homeOptions;
        }
        // lib.optionalAttrs (hostOptions != null) {
          ${hostClass}.expr = hostOptions;
        };
      };
    in
    {
      programs.vscode.profiles.default.userSettings."nix.serverSettings".nixd = nixdSettings;
    };

  mkNeovimNixdConfig =
    context:
    {
      lib,
      osConfig ? null,
      pkgs,
      ...
    }:
    let
      inherit (nixdExpressions context { inherit lib osConfig pkgs; })
        hostClass
        hostOptions
        homeOptions
        nixpkgsExpr
        ;
      hostSettings = lib.optionalString (hostOptions != null) ''
        [${builtins.toJSON hostClass}] = {
          expr = ${builtins.toJSON hostOptions},
        },
      '';
    in
    lib.mkIf (homeOptions != null) {
      programs.neovim.initLua = ''
        vim.lsp.config("nixd", {
          cmd = { "nixd" },
          filetypes = { "nix" },
          root_markers = { "flake.nix", "flake.lock", ".git" },
          settings = {
            nixd = {
              nixpkgs = {
                expr = ${builtins.toJSON nixpkgsExpr},
              },
              formatting = {
                command = { "nixfmt" },
              },
              options = {
                ${hostSettings}
                home_manager = {
                  expr = ${builtins.toJSON homeOptions},
                },
                flake_parts = {
                  expr = string.format('let flake = %s; in flake.debug.options // flake.currentSystem.options', '${flakeExpr}')
                },
              },
            },
          },
        })

        vim.lsp.enable("nixd")
      '';
    };
in
{
  den.aspects.development.languages.nix = {
    homeManager = { pkgs, ... }: {
      home.packages = with pkgs; [
        nil
        nixd
        nixfmt
      ];
    };
  };

  den.aspects.development.editors.vscode = {
    includes = [ den.aspects.development.editors.vscode.standalone ];
  };

  den.aspects.development.editors.vscode.standalone =
    { home, ... }:
    # Homes bound to a declared host get the host variant from languages.nix.includes.
    lib.optionalAttrs (!(home.host ? class)) {
      homeManager = mkVSCodeNixdConfig { homeName = home.name; };
    };

  den.aspects.development.languages.nix.includes = [
    (
      {
        host,
        home ? null,
        ...
      }:
      let
        context = {
          inherit host;
        }
        // lib.optionalAttrs (home != null) { homeName = home.name; };
      in
      {
        homeManager.imports = [
          (mkVSCodeNixdConfig context)
          (mkNeovimNixdConfig context)
        ];
      }
    )
  ];

  den.aspects.development.editors.neovim = {
    includes = [ den.aspects.development.editors.neovim.standalone ];
  };

  den.aspects.development.editors.neovim.standalone =
    { home, ... }:
    # Homes bound to a declared host get the host variant from languages.nix.includes.
    lib.optionalAttrs (!(home.host ? class)) {
      homeManager = mkNeovimNixdConfig { homeName = home.name; };
    };

}
