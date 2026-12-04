_: {
  den.aspects.darwin.hmDarwin =
    { lib, ... }:
    {
      programs.neovide.package = null;
      programs.neovide.settings.frame = lib.mkForce "transparent";
    };
}
