{ den, lib, ... }:
let
  route =
    fromClass: intoClass:
    den.lib.policy.route {
      inherit fromClass intoClass;
      path = [ ];
    };
in
{
  den.classes = {
    sopsNixos.description = "NixOS modules requiring SOPS.";
    sopsDarwin.description = "nix-darwin modules requiring SOPS.";
    sopsHome.description = "Home Manager configuration requiring SOPS.";
    sopsHmLinux.description = "Linux-only Home Manager configuration requiring SOPS.";
  };

  den.policies.sops-system =
    { host, ... }:
    lib.optional (host.class == "nixos") (route "sopsNixos" "nixos")
    ++ lib.optional (host.class == "darwin") (route "sopsDarwin" "darwin");

  den.policies.sops-home =
    # Den matches the user context by the policy argument names.
    # deadnix: skip
    { host, user, ... }:
    [ (route "sopsHome" "homeManager") ]
    ++ lib.optional (host.class == "nixos") (route "sopsHmLinux" "homeManager");

  den.aspects.security.sops.collect.includes = [
    den.policies.sops-system
    den.policies.sops-home
  ];
}
