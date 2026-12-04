{
  inputs,
  lib,
  self,
  ...
}:
let
  mkNode = activate: name: configuration: hostname: {
    ${lib.last (lib.splitString "@" name)} = {
      inherit hostname;
      sshUser = "root";
      remoteBuild = false;
      fastConnection = true;

      profiles.system = {
        user = "root";
        activationTimeout = 1800;
        path =
          let
            system = configuration.pkgs.stdenv.hostPlatform.system;
          in
          inputs.deploy-rs.lib.${system}.activate.${activate} configuration;
      };
    };
  };

  nixosNodes = lib.foldl' lib.recursiveUpdate { } (
    lib.mapAttrsToList (
      name: configuration:
      if configuration.config.wsl.enable or false then
        { }
      else
        mkNode "nixos" name configuration (
          if lib.hasSuffix "@remote" name then "192.168.122.62" else configuration.config.networking.hostName
        )
    ) self.nixosConfigurations
  );

  darwinNodes = lib.foldl' lib.recursiveUpdate { } (
    lib.mapAttrsToList (
      name: configuration: mkNode "darwin" name configuration configuration.config.networking.hostName
    ) self.darwinConfigurations
  );
in
{
  flake.deploy.nodes = nixosNodes // darwinNodes;
}
