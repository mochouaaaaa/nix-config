{ den, config, ... }:
{
  den.schema.host.includes = [
    ({ user, ... }: {
      nixos.users.users.${user.userName} = {
        group = "users";
        initialHashedPassword = config.myvars.initialHashedPassword;
      };
    })
    den.aspects.host.users
  ];
  den.aspects.host.users = {
    nixos.users.mutableUsers = false;
  };
}
