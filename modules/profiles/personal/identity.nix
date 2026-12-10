{
  den.aspects.profiles.personal.user =
    { user, lib, ... }:
    {
      description = lib.mkDefault user.userName;
    };
}
