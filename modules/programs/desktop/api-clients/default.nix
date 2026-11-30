{ den, ... }:
{
  den.aspects.programs.desktop.api-clients.includes = [
    den.aspects.desktop-programs._.api-clients
  ];

  den.aspects.desktop-programs.provides.api-clients = {
    includes = [ den.aspects.hm-platforms ];
    hmLinux = { pkgs, ... }: {
      home.packages = [
        pkgs.hoppscotch
        pkgs.cartero
      ];
    };
  };
}
