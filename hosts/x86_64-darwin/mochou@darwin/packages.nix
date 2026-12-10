{ userName, ... }:
{
  ${userName}.homeManager.xdg.userDirs.projects = "/Volumes/Code/Projects";
  darwin = { pkgs, ... }: {
    networking.computerName = "mochou’s MacBook Pro";
    environment.systemPackages = [ pkgs.deploy-rs ];
  };
}
