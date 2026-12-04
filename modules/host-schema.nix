{
  inputs,
  lib,
  ...
}:
{
  den.schema.host =
    { config, ... }:
    let
      homeManagerInput =
        if config.class == "darwin" && config.system == "x86_64-darwin" then
          inputs.home-manager-darwin
        else
          inputs.home-manager;
    in
    {
      instantiate =
        args:
        (
          if config.class == "darwin" then
            (if config.system == "x86_64-darwin" then inputs.nix-darwin else inputs.darwin).lib.darwinSystem
          else
            inputs.nixpkgs.lib.nixosSystem
        )
          {
            modules = args.modules ++ [
              {
                home-manager.extraSpecialArgs.hmLib = homeManagerInput.lib.hm;
              }
            ];
            specialArgs = { inherit inputs; };
          };
      home-manager.module = lib.mkIf (config.class == "darwin") (
        if config.system == "x86_64-darwin" then
          inputs.home-manager-darwin.darwinModules.home-manager
        else
          inputs.home-manager.darwinModules.home-manager
      );
    };

}
