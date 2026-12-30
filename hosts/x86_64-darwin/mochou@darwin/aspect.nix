{ den, ... }:
{
  host.settings.deploy.enable = true;

  includes = with den.aspects; [
    security.sops
    development.codeing.all
    (profiles.workstation.full { })
  ];

  darwin.system.stateVersion = 6;
  homeManager.home.stateVersion = "24.11";
}
