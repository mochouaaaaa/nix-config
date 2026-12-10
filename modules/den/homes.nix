{
  den,
  lib,
  inputs,
  ...
}:
let
  hostsDir = ../../hosts;
  directories = path: lib.filterAttrs (_: type: type == "directory") (builtins.readDir path);
  # Intel macOS stays on the 26.05 package set, matching host-schema.nix.
  homeFor =
    system:
    {
      inherit system;
      pkgs = import (if system == "x86_64-darwin" then inputs.nixpkgs-darwin else inputs.nixpkgs) {
        inherit system;
        inherit (den.lib.nixpkgs) config;
        overlays = [ den.lib.nixpkgs.common ];
      };
    }
    // lib.optionalAttrs (system == "x86_64-darwin") {
      instantiate = inputs.home-manager-darwin.lib.homeManagerConfiguration;
    };
in
{
  # Standalone Home Manager: one `user@host` home per host directory, exposed as
  # homeConfigurations."user@host" (usable without NixOS/nix-darwin).
  # Flat form with explicit `system`: den only treats lib.systems.flakeExposed
  # keys as system groups, and x86_64-darwin is no longer in that list.
  den.homes = lib.mkMerge (
    lib.mapAttrsToList (
      system: _: lib.mapAttrs (_: _: homeFor system) (directories (hostsDir + "/${system}"))
    ) (directories hostsDir)
  );

  # Host aspects set stateVersion for nested homes; standalone homes need a fallback.
  den.default.homeManager.home.stateVersion = lib.mkDefault "24.11";

  # User-level content normally attached via den.schema.user.includes; standalone
  # homes resolve at home scope and need it attached here as well.
  den.schema.home.includes = [
    den.aspects.profiles.personal
    den.policies.hm-platforms
    ({ home }: { includes = home.user.roles or [ ]; })
    # Bound to a declared host: pull in the host aspect so its HM content reaches the standalone home.
    ({ home }: lib.optionalAttrs (home.host ? class) { includes = [ home.host.aspect ]; })
  ];
}
