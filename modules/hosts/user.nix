{ den, ... }: {
  den.aspects.host.users = { user }: {
    provides.to-users.user = {
      description = "${user.userName}. up up up!";
    };

    nixos = { myvars, ... }: {
      users.mutableUsers = false;
      users.users.${user.userName} = {
        group = "users";
        inherit (myvars) initialHashedPassword;
      };
    };
  };

  den.default.user = {

  };

  den.schema.host.includes = [ den.aspects.host.users ];
}
