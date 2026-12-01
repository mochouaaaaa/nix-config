let
  mkNixdConfig =
    {
      configuration,
      systemOptionName,
    }:
    user:
    {
      osConfig ? null,
      pkgs,
      ...
    }:
    let
      flakeExpr = "(builtins.getFlake (toString ./.))";
      hasOsConfig = osConfig != null;
      hostExpr =
        if hasOsConfig then
          "${flakeExpr}.${configuration}.\"${user.userName}@${osConfig.networking.hostName}\""
        else
          null;
      optionsExpr = if hasOsConfig then "${hostExpr}.options" else null;
      nixpkgsExpr = if hasOsConfig then "${hostExpr}.pkgs" else "import ${pkgs.path} {}";
      optionSettings =
        if hasOsConfig then
          ''
            [${builtins.toJSON systemOptionName}] = {
              expr = ${builtins.toJSON optionsExpr},
            },
            home_manager = {
              expr = ${builtins.toJSON "${optionsExpr}.home-manager.users.type.getSubOptions []"},
            },
          ''
        else
          "";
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
  den.aspects.editors.provides.neovim = {

    homeManager = { pkgs, ... }: {
      programs.neovim.extraPackages = with pkgs; [
        nil
        nixd
        nixfmt
      ];
    };

    hmDarwin =
      { user }:
      mkNixdConfig {
        configuration = "darwinConfigurations";
        systemOptionName = "darwin";
      } user;

    hmLinux =
      { user }:
      mkNixdConfig {
        configuration = "nixosConfigurations";
        systemOptionName = "nixos";
      } user;

  };

}
