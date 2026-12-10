{
  den.aspects.programs.desktop.networking.wireshark = {
    includes = [
      ({ user, ... }: {
        nixos.users.users.${user.userName} = {
          extraGroups = [ "wireshark" ];
        };
      })
    ];
    nixos =
      { pkgs, ... }:
      {
        programs.wireshark.enable = true;
        environment.systemPackages = [ pkgs.wireshark-cli ];
        users.groups.wireshark = { };
      };

    # Wireshark's GUI package is temporarily disabled on macOS.
    darwinApplications = {
      homebrew.casks = [ "wireshark-app" ];
    };
  };
}
