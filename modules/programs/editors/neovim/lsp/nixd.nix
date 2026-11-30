let
  mkNixdConfig =
    {
      configuration,
      systemOptionName,
    }:
    user:
    {
      host,
      ...
    }:
    let
      flakeExpr = "(builtins.getFlake (toString ./.))";
      hostExpr = "${flakeExpr}.${configuration}.\"${user.userName}@${host.hostName}\"";
      optionsExpr = "${hostExpr}.options";
      nixpkgsExpr = "${hostExpr}.pkgs";
      homeManagerOptionsExpr = "${optionsExpr}.home-manager.users.type.getSubOptions []";
    in
    {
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
                [${builtins.toJSON systemOptionName}] = {
                  expr = ${builtins.toJSON optionsExpr},
                },
                home_manager = {
                  expr = ${builtins.toJSON homeManagerOptionsExpr},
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
  den.aspects.editors.provides.neovim.homeManager = { pkgs, ... }: {
    programs.neovim.extraPackages = with pkgs; [
      nil
      nixd
      nixfmt
    ];
  };

  den.aspects.darwin.includes = [
    ({ user }: {
      homeManager = mkNixdConfig {
        configuration = "darwinConfigurations";
        systemOptionName = "darwin";
      } user;
    })
  ];

  den.aspects.linux.includes = [
    ({ user }: {
      homeManager = mkNixdConfig {
        configuration = "nixosConfigurations";
        systemOptionName = "nixos";
      } user;
    })
  ];
}
