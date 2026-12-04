{ den, ... }:
{
  includes = [
    den.aspects.profiles.wsl
  ];

  nixos = { host, ... }: {
    nixpkgs.hostPlatform = host.system;
  };
}
