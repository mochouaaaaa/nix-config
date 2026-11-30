{ den, ... }:
{
  includes = [
    den.aspects.profiles.wsl

    ({ user }: {
      nixos.wsl.defaultUser = user.userName;
    })
  ];

  nixos = { host, ... }: {
    networking.hostName = host.hostName;
    nixpkgs.hostPlatform = host.system;
  };
}
