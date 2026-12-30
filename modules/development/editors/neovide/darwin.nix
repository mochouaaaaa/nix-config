_: {
  den.aspects.development.editors.neovide.hmDarwin =
    { lib, ... }:
    {
      programs.neovide.package = null;
      programs.neovide.settings.frame = lib.mkForce "transparent";
    };
}
