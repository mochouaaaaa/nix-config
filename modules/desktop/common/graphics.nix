{
  den.aspects.desktop.base.nixos =
    {
      lib,
      pkgs,
      ...
    }:
    {
      hardware.graphics.enable = lib.mkDefault true;
      environment.variables.NIXOS_OZONE_WL = "1";
      programs.gdk-pixbuf.modulePackages = [ pkgs.librsvg ];
    };
}
