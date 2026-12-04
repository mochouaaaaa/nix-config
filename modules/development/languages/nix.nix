{ den, ... }:
let
  mkVSCodeNixdConfig =
    {
      user ? null,
      host ? null,
      homeName ? null,
    }:
    {
      lib,
      osConfig ? null,
      pkgs,
      ...
    }:
    let
      flakeExpr = "(builtins.getFlake (builtins.toString ./.))";
      hasHostConfig = osConfig != null && host != null && user != null;
      hasStandaloneHome = homeName != null;
      configuration = if hasHostConfig then "${host.class}Configurations" else null;
      hostExpr =
        if hasHostConfig then
          "${flakeExpr}.${configuration}.\"${user.userName}@${host.hostName}\""
        else
          null;
      optionsExpr = if hasHostConfig then "${hostExpr}.options" else null;
      nixdSettings = {
        nixpkgs.expr = if hasHostConfig then "${hostExpr}.pkgs" else "import ${pkgs.path} {}";
        formatting.command = [ (lib.getExe pkgs.nixfmt) ];
      }
      // lib.optionalAttrs hasHostConfig {
        options = {
          "${host.class}".expr = optionsExpr;
          "home-manager".expr = "${optionsExpr}.home-manager.users.type.getSubOptions []";
        };
      }
      // lib.optionalAttrs hasStandaloneHome {
        options."home-manager".expr = "${flakeExpr}.homeConfigurations.\"${homeName}\".options";
      };
    in
    {
      programs.vscode.profiles.default.userSettings."nix.serverSettings".nixd = nixdSettings;
    };

  mkNeovimNixdConfig =
    {
      user ? null,
      host ? null,
      homeName ? null,
    }:
    {
      lib,
      osConfig ? null,
      pkgs,
      ...
    }:
    let
      flakeExpr = "(builtins.getFlake (toString ./.))";
      hasHostConfig = osConfig != null && host != null && user != null;
      hasStandaloneHome = homeName != null;
      configuration = if hasHostConfig then "${host.class}Configurations" else null;
      hostExpr =
        if hasHostConfig then
          "${flakeExpr}.${configuration}.\"${user.userName}@${host.hostName}\""
        else
          null;
      optionsExpr = if hasHostConfig then "${hostExpr}.options" else null;
      nixpkgsExpr = if hasHostConfig then "${hostExpr}.pkgs" else "import ${pkgs.path} {}";
      optionSettings =
        if hasHostConfig then
          ''
            [${builtins.toJSON host.class}] = {
              expr = ${builtins.toJSON optionsExpr},
            },
            home_manager = {
              expr = ${builtins.toJSON "${optionsExpr}.home-manager.users.type.getSubOptions []"},
            },
          ''
        else if hasStandaloneHome then
          ''
            home_manager = {
              expr = ${builtins.toJSON "${flakeExpr}.homeConfigurations.\"${homeName}\".options"},
            },
          ''
        else
          "";
    in
    lib.mkIf (hasHostConfig || hasStandaloneHome) {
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
                ${optionSettings}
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
  den.aspects.languages.nix = {
    homeManager = { pkgs, ... }: {
      home.packages = with pkgs; [
        nil
        nixd
        nixfmt
      ];
    };

    vscode-settings =
      { lib, pkgs, ... }:
      [
        {
          "[nix]" = {
            "editor.defaultFormatter" = "brettm12345.nixfmt-vscode";
            "editor.formatOnSave" = true;
            "editor.tabSize" = 2;
          };
          "nix.enableLanguageServer" = true;
          "nix.hiddenLanguageServerErrors" = [ "textDocument/definition" ];
          "nix.serverPath" = lib.getExe pkgs.nixd;
        }
      ];

    vscode-extensions = { pkgs, ... }: with pkgs.vscode-extensions;
      [
        jnoortheen.nix-ide
        bbenoist.nix
        brettm12345.nixfmt-vscode
      ];
  };

  den.aspects.editors.provides.vscode = {
    includes = [ den.aspects.editors.provides.vscode.standalone ];
  };

  den.aspects.editors.provides.vscode.standalone =
    { home, ... }:
    {
      homeManager = mkVSCodeNixdConfig { homeName = home.name; };
    };

  den.aspects.languages.nix.provides.to-users =
    { user, host, ... }:
    {
      homeManager.imports = [
        (mkVSCodeNixdConfig { inherit user host; })
        (mkNeovimNixdConfig { inherit user host; })
      ];
    };

  den.aspects.editors.provides.neovim = {
    includes = [ den.aspects.editors.provides.neovim.standalone ];
  };

  den.aspects.editors.provides.neovim.standalone =
    { home, ... }:
    {
      homeManager = mkNeovimNixdConfig { homeName = home.name; };
    };

}
