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
          ]
        else
          [ (if host.class == "darwin" then "Darwin" else "Linux") ];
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

in
{
  # Register these keys so Den recognizes them as classes in nested aspects.
  # hm-platforms forwards their modules to homeManager on the matching platform.
  den.classes = {
    hmDarwin.description = "Darwin Home Manager configuration";
    hmLinux.description = "Linux Home Manager configuration";
  };

  den.aspects.hm-platforms = hmPlatforms;

  den.aspects.linux.includes = [ den.aspects.hm-platforms ];
  den.aspects.darwin.includes = [ den.aspects.hm-platforms ];
}
