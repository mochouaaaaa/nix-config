{

  flake-file.inputs.nextkde = {
    url = "github:NextKde/NextKde?ref=main";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.aspects = {
    desktop.sessions.kde = {

      nixos =
        {
          lib,
          pkgs,
          inputs,
          ...
        }:
        {
          imports = [ inputs.nextkde.nixosModules.kos ];
          services.kos.enable = true;
          systemd.user.services.plasma-plasmashell.enable = false;

          services = {
            desktopManager.plasma6.enable = true;
          };

          security.pam.services = {
            login.kwallet.enable = lib.mkForce false;
            kde.kwallet.enable = lib.mkForce false;
          };

          qt = {
            enable = true;
            style = "kvantum";
          };

          programs.xwayland.enable = true;

          environment.plasma6.excludePackages = with pkgs.kdePackages; [
            plasma-browser-integration
            konsole
            krunner
            discover
            kate
            kwrited
            kwallet
          ];
        };
    };
  };
}
