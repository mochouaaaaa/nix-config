{ den, userName, ... }:
{
  host.settings.deploy = {
    enable = true;
    hostname = "192.168.122.62";
    buildUser = userName;
  };
  ${userName}.user.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIECNEOhSUgaHrFy8WYaHcFTTyeBDaS2bNXj/mE7RCkGo nn.mochou+github@gmail.com"
  ];

  includes = with den.aspects; [
    profiles.server.base
    # preservation
  ];

  nixos.system.stateVersion = "26.05";
  homeManager.home.stateVersion = "26.05";
}
