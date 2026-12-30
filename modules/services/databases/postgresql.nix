{
  den.aspects.services.databases.postgresql.persist.directories = [
    {
      directory = "/var/lib/postgresql";
      user = "postgres";
      group = "postgres";
      mode = "0700";
    }
  ];
  den.aspects.services.databases.postgresql.nixos =
    { host, lib, ... }:
    {
      services.postgresql = {
        enable = true;
        enableJIT = true;
        enableTCPIP = true;
        # Local accounts use peer authentication; TCP passwords are provisioned separately.
        authentication = lib.mkDefault "local all all peer\nhost all all 127.0.0.1/32 scram-sha-256\nhost all all ::1/128 scram-sha-256";
        settings = {
          listen_addresses = lib.mkDefault "localhost";
          password_encryption = "scram-sha-256";
          log_connections = true;
          log_disconnections = true;
          log_statement = "ddl";
        };
        ensureDatabases = [ host.primaryUser ];
        ensureUsers = [
          {
            name = host.primaryUser;
            ensureDBOwnership = true;
          }
        ];
      };
    };
}
