{ den, lib, ... }:
{
  den.classes.darwinApplications.description = "Applications requested by a user and installed by their Darwin host";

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
  den.schema.user.includes = [ den.policies.darwin-applications ];
}
