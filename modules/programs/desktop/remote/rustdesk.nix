{
  den.aspects.programs.desktop.remote.rustdesk = {
    nixos = { pkgs, ... }: {
      environment.systemPackages = [
        pkgs.rustdesk-flutter
      ];
    };
  };

  den.aspects.programs.desktop.remote.rustdesk.darwinApplications = {
    homebrew.casks = [ "rustdesk" ];
  };
}
