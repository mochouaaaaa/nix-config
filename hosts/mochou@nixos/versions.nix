{
  nixos.system.stateVersion = "25.05";

  includes = [
    ({ user }: {
      homeManager.home.stateVersion = "24.11";
    })
  ];
}
