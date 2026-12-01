{ den, ... }:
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
      osConfig ? null,
      ...
    }:
    let
      flakeExpr = "(builtins.getFlake (builtins.toString ./.))";
      hasOsConfig = osConfig != null;
      hostExpr =
        if hasOsConfig then
          "${flakeExpr}.${configuration}.\"${user.userName}@${osConfig.networking.hostName}\""
        else
          null;
      optionsExpr = if hasOsConfig then "${hostExpr}.options" else null;
      nixdSettings = {
        nixpkgs.expr = if hasOsConfig then "${hostExpr}.pkgs" else "import ${pkgs.path} {}";
        formatting.command = [ (lib.getExe pkgs.nixfmt) ];
      }
      // lib.optionalAttrs hasOsConfig {
        options = {
          "${systemOptionName}".expr = optionsExpr;
          "home-manager".expr = "${optionsExpr}.home-manager.users.type.getSubOptions []";
        };
      };
    in
    {
      programs.vscode.profiles.default.userSettings."nix.serverSettings".nixd = nixdSettings;
    };
in
{
  # Keep nixd available even when Neovim is disabled.
  den.aspects.editors.provides.vscode = {
    includes = [ den.aspects.hm-platforms ];

    hmDarwin =
      { user }:
      mkNixdConfig {
        configuration = "darwinConfigurations";
        systemOptionName = "nix-darwin";
      } user;

    hmLinux =
      { user }:
      mkNixdConfig {
        configuration = "nixosConfigurations";
        systemOptionName = "nixos";
      } user;

    homeManager =
      { pkgs, ... }:
      {
        home.packages = [
          pkgs.nixd
          pkgs.nixfmt
        ];
      };
  };

}
