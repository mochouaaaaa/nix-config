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
    microvm.description = "MicroVM guest configuration";
    darwinApplications.description = "Applications requested by a user and installed by their Darwin host";
  };

  den.policies.hm-platforms = { host, ... }: [
    (den.lib.policy.route {
      fromClass = platformClass host;
      intoClass = "homeManager";
      path = [ ];
    })
  ];

  den.policies.microvm-to-nixos =
    { host, ... }:
    lib.optional (host.class == "nixos") (
      den.lib.policy.route {
        fromClass = "microvm";
        intoClass = "nixos";
        path = [ ];
      }
    );

  den.schema.host.includes = [ den.policies.microvm-to-nixos ];

  den.policies.darwin-applications =
    { host, user, ... }:
    lib.optional (host.class == "darwin") (
      den.lib.policy.route {
        fromClass = "darwinApplications";
        intoClass = "darwin";
        receiver = host;
        adaptArgs = args: args // { inherit user; };
        path = [ ];
      }
    );

  den.schema.user = {
    includes = [
      den.policies.hm-platforms
      den.policies.darwin-applications
    ];

    imports = [
      ({ host, ... }: {
        classes = lib.mkDefault (
          [
            "user"
            "homeManager"
            "hjem"
            (platformClass host)
          ]
          ++ lib.optional (host.class == "darwin") "darwinApplications"
        );
      })
    ];
  };
}
