{ den, lib, ... }:
let
  platformClass =
    host:
    if host.class == "darwin" then
      "hmDarwin"
    else if host.class == "nixos" then
      "hmLinux"
    else
      throw "Unsupported host class '${host.class}' for Home Manager platform routing.";
in
{
  den.classes = {
    hmDarwin.description = "Darwin Home Manager configuration";
    hmLinux.description = "Linux Home Manager configuration";
  };

  den.policies.hm-platforms = { host, ... }: [
    (den.lib.policy.route {
      fromClass = platformClass host;
      intoClass = "homeManager";
      path = [ ];
    })
  ];

  den.schema.user = {
    includes = [
      den.policies.hm-platforms
    ];

    imports = [
      ({ host, ... }: {
        classes = lib.mkDefault (
          [
            "homeManager"
            "user"
            (platformClass host)
          ]
          ++ lib.optional (host.class == "darwin") "darwinApplications"
        );
      })
    ];
  };
}
