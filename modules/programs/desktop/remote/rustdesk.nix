{
  den.aspects.programs.desktop.remote.provides.rustdesk = {
    nixos = { pkgs, ... }: {
      environment.systemPackages = [
        pkgs.rustdesk-flutter
      ];
    };
  };

  den.aspects.desktop-remote.darwin = {
    homebrew.casks = [ "rustdesk" ];
  };
}
