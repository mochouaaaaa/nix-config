{ den, ... }:
{
  den.schema.host.includes = [
    den.batteries.host-aspects
    den.batteries.mutual-provider

  ];

  den.schema.user = {
    includes = [
      den.batteries.host-aspects
      den.batteries.define-user
      den.batteries.primary-user
    ];
  };

  # Standalone homes resolve at home scope; define-user's hmContext needs `{ home }`.
  den.schema.home.includes = [ den.batteries.define-user ];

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
