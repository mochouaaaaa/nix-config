{ den, ... }:
{
  den.aspects.programs.desktop.api-clients.includes = [
    den.aspects.programs.desktop.api-clients.provides.api-clients
  ];

  den.aspects.programs.desktop.api-clients.provides.api-clients = {
    hmLinux = { pkgs, ... }: {
      home.packages = [
        pkgs.hoppscotch
        pkgs.cartero
      ];
    };
  };
}
