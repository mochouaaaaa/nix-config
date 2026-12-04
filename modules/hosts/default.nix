{ den, ... }:
{
  den.schema.host.includes = [
    den.batteries.host-aspects
    den.batteries.user-aspects
    den.batteries.mutual-provider

    den.aspects.openssh
    den.aspects.shell.zsh
    den.aspects.host.git
  ];

  den.schema.user = {
    includes = [
      den.batteries.host-aspects
      den.batteries.define-user
      den.batteries.primary-user
    ];
  };

  den.default = {
    includes = [
      den.batteries.hostname

      den.batteries.inputs'
      den.batteries.flake-scope
    ];

    homeManager.home.enableNixpkgsReleaseCheck = false;
    os = {
      time.timeZone = "Asia/Shanghai";
    };

  };
}
