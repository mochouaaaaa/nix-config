{
  nixos.system.stateVersion = "26.05";

  includes = [
    ({ user }: {
      homeManager.home.stateVersion = "26.05";
    })
  ];
}
