{ den, ... }:
{
  host.settings.deploy.enable = true;

  includes = with den.aspects; [
    security.sops
    development.codeing.all
    (profiles.workstation.development {
      applications = with den.aspects.profiles.desktop.apps; [
        darwin.inputs
        darwin.media
        darwin.browsers
        remote
        networking
        utilities
      ];
    })
  ];

  os.system.stateVersion = 6;
  homeManager.home.stateVersion = "24.11";
}
