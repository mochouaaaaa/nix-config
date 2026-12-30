{
  inputs,
  inputsFor,
  lib,
  ...
}:
{
  den.lib.hostIdentity =
    name:
    let
      identity = builtins.match "([^@]+)@([^@]+)" name;
    in
    assert lib.assertMsg (
      identity != null
    ) "Invalid host identity '${name}', expected <username>@<hostname>.";
    {
      userName = builtins.elemAt identity 0;
      hostName = builtins.elemAt identity 1;
    };

  den.schema.host =
    { config, ... }:
    let
      selected = inputsFor config.system;
    in
    {
      options.primaryUser = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Primary administrator; other users do not inherit administrator privileges.";
      };
      config = {
        # den key is the bare host name; flake outputs keep <user>@<host>.
        intoAttr =
          lib.mkIf
            (builtins.elem config.class [
              "nixos"
              "darwin"
            ])
            (
              lib.mkDefault [
                "${config.class}Configurations"
                "${config.primaryUser}@${config.name}"
              ]
            );
        instantiate =
          args:
          (
            if config.class == "darwin" then
              selected.darwin.lib.darwinSystem
            else
              selected.nixpkgs.lib.nixosSystem
          )
            {
              inherit (args) modules;
              specialArgs = { inherit inputs; };
            };
        home-manager.module = lib.mkIf (
          config.class == "darwin"
        ) selected.home-manager.darwinModules.home-manager;
      };
    };

}
