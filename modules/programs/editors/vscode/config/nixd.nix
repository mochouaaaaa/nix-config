let
  mkNixdConfig =
    {
      configuration,
      systemOptionName,
    }:
    user:
    {
      lib,
      pkgs,
      host,
      ...
    }:
    let
      flakeExpr = "(builtins.getFlake (builtins.toString ./.)).";
      hostExpr = "${flakeExpr}${configuration}.\"${user.userName}@${host.hostName}\"";
      optionsExpr = "${hostExpr}.options";
    in
    {
      programs.vscode.profiles.default.userSettings."nix.serverSettings".nixd = {
        nixpkgs.expr = "${hostExpr}.pkgs";
        formatting.command = [ (lib.getExe pkgs.nixfmt) ];
        options = {
          "${systemOptionName}".expr = optionsExpr;
          "home-manager".expr = "${optionsExpr}.home-manager.users.type.getSubOptions []";
        };
      };
    };
in
{
  # Keep nixd available even when Neovim is disabled.
  den.aspects.editors.provides.vscode.homeManager =
    { pkgs, ... }:
    {
      home.packages = [
        pkgs.nixd
        pkgs.nixfmt
      ];
    };

  # Platform modules provide the matching flake output and option namespace.
  den.aspects.darwin.includes = [
    ({ user }: {
      homeManager = mkNixdConfig {
        configuration = "darwinConfigurations";
        systemOptionName = "nix-darwin";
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
