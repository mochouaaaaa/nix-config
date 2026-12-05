{ den, ... }:
{
  den.schema.wsl-host.includes = [
    {
      nixos = { lib, ... }: {
        boot.loader.limine.enable = lib.mkForce false;
      };
    }
  ];

  den.aspects = {

    core = {
      includes = [ den.aspects.core.boot.provides.limine ];
    };

    core.boot.provides.limine = {
      nixos =
        {
          lib,
          ...
        }:
        {
          boot.loader = {
            systemd-boot.enable = lib.mkForce false;
            grub.enable = lib.mkForce false;

            limine = {
              enable = true;
              maxGenerations = 10;
              force = true;
              style = {
                wallpapers = [ ];
                graphicalTerminal = {
                  palette = "1e1e2e;f38ba8;a6e3a1;f9e2af;89b4fa;f5c2e7;94e2d5;cdd6f4";
                  brightPalette = "585b70;f38ba8;a6e3a1;f9e2af;89b4fa;f5c2e7;94e2d5;cdd6f4";
                  background = "1e1e2e";
                  foreground = "cdd6f4";
                  brightBackground = "585b70";
                  brightForeground = "cdd6f4";
                };
              };
              extraConfig = ''
                timeout: 15
                graphics: yes
              '';
            };
          };
        };
    };
  };
}
