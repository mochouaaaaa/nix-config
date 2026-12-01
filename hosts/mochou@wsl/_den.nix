{ den, ... }:
{
  includes = [
    den.aspects.profiles.wsl
  ];

  os = { host, ... }: {
    networking.hostName = host.hostName;
  };

  nixos = { user, host, ... }: {
    wsl.defaultUser = user.userName;
    nixpkgs.hostPlatform = host.system;
  };
}
