{ den, lib, ... }:
let
  # Platform from `system`: works for NixOS/Darwin hosts and standalone homes
  # (whose synthetic host is classless, or null for plain `user` homes).
  systemOf =
    {
      host ? null,
      home ? null,
      ...
    }:
    if home != null then home.system else host.system or null;
  isDarwin = system: system != null && lib.hasSuffix "darwin" system;
  platformClass = system: if isDarwin system then "hmDarwin" else "hmLinux";
  isDarwinHost = ctx: (ctx.home or null) == null && (ctx.host.class or null) == "darwin";
in
{
  den.classes = {
    hmDarwin.description = "Darwin Home Manager configuration";
    hmLinux.description = "Linux Home Manager configuration";
    microvm.description = "MicroVM guest configuration";
    darwinApplications.description = "Applications requested by a user and installed by their Darwin host";
  };

  den.policies.hm-platforms =
    ctx:
    let
      system = systemOf ctx;
    in
    lib.optional (system != null) (
      den.lib.policy.route {
        fromClass = platformClass system;
        intoClass = "homeManager";
        path = [ ];
      }
    );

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
    { host, user, ... }@ctx:
    lib.optional (isDarwinHost ctx) (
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
      (
        { host, ... }:
        let
          integrated = (host.homeManagerMode or "integrated") == "integrated";
        in
        {
          classes = lib.mkDefault (
            [ "user" ]
            ++ lib.optional integrated "homeManager"
            ++ [ (platformClass (host.system or null)) ]
            ++ lib.optional ((host.class or null) == "darwin") "darwinApplications"
          );
        }
      )
    ];
  };
}
