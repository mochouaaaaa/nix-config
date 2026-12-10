{ den, ... }:
{
  den.aspects.programs.desktop.api-clients.includes = [
    den.aspects.programs.desktop.api-clients.api-clients
  ];

  den.aspects.programs.desktop.api-clients.api-clients = {
    hmLinux = { pkgs, ... }: {
      home.packages = [
        pkgs.hoppscotch
        pkgs.cartero
      ];
    };
  };
}
