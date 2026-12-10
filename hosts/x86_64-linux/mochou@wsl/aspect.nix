{ den, ... }:
{
  host.wsl.enable = true;

  includes = [
    den.aspects.profiles.wsl.development
  ];

  os.system.stateVersion = "25.05";
  homeManager.home.stateVersion = "24.11";
}
