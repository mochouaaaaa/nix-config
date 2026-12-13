{
  inputs,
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
    {
      options.primaryUser = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Primary administrator; other users do not inherit administrator privileges.";
      };
      options.homeManagerMode = lib.mkOption {
        type = lib.types.enum [
          "integrated"
          "standalone"
        ];
        default = "integrated";
        description = ''
          Whether Home Manager is managed with the host system or through the
          standalone homeConfigurations output.
        '';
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
              (if config.system == "x86_64-darwin" then inputs.nix-darwin else inputs.darwin).lib.darwinSystem
            else
              inputs.nixpkgs.lib.nixosSystem
          )
            {
              inherit (args) modules;
              specialArgs = { inherit inputs; };
            };
        home-manager.module = lib.mkIf (config.class == "darwin") (
          if config.system == "x86_64-darwin" then
            inputs.home-manager-darwin.darwinModules.home-manager
          else
            inputs.home-manager.darwinModules.home-manager
        );
      };
    };

}
