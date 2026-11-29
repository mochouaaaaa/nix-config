{
  den.aspects.desktop-programs.provides.networking.provides.wireshark = { user, ... }: {
    nixos =
      { pkgs, ... }:
      {
        programs.wireshark.enable = true;
        environment.systemPackages = [ pkgs.wireshark-cli ];
        users.groups.wireshark = { };
        users.users.${user.userName}.extraGroups = [ "wireshark" ];
      };

    # Wireshark's GUI package is temporarily disabled on macOS.
    darwin = {
      homebrew.casks = [ "wireshark-app" ];
    };
  };
}
