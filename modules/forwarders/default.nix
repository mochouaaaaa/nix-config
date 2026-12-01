{ den, lib, ... }:
let
  hmPlatforms =
    {
      aspect-chain,
      host ? null,
      ...
    }:
    let
      platformClasses =
        if host == null then
          [
            "Linux"
            "Darwin"
            "Aarch64"
            "64bit"
          ]
        else
          [ (if host.class == "darwin" then "Darwin" else "Linux") ]
          ++ lib.optional (lib.hasPrefix "aarch64" host.system) "Aarch64"
          ++ lib.optional (lib.hasPrefix "x86_64" host.system) "64bit";
    in
    den.batteries.forward {
      each = platformClasses;
      fromClass = platform: "hm${platform}";
      intoClass = _: "homeManager";
      intoPath = _: [ ];
      fromAspect = _: lib.head aspect-chain;
      guard = { pkgs, ... }: platform: lib.mkIf pkgs.stdenv.hostPlatform."is${platform}";
      adaptArgs = { config, ... }: { osConfig = config; };
    };

  nixClass =
    { aspect-chain, ... }:
    den.batteries.forward {
      each = [
        "nixos"
        "darwin"
        "homeManager"
      ];
      fromClass = _: "nix";
      intoClass = lib.id;
      intoPath = _: [
        "nix"
        "settings"
      ];
      fromAspect = _: lib.head aspect-chain;
      adaptArgs = lib.id;
    };
in
{
  den.aspects.hm-platforms = hmPlatforms;
  den.aspects.nix-class = nixClass;

  den.schema.home.includes = [ den.aspects.hm-platforms ];
  den.schema.user.includes = [ den.aspects.nix-class ];
  den.schema.host.includes = [ den.aspects.openssh ];

  den.aspects.linux.includes = [ den.aspects.hm-platforms ];
  den.aspects.darwin.includes = [ den.aspects.hm-platforms ];
}
