{
  darwin.system.stateVersion = 6;

  includes = [
    ({ user }: {
      homeManager.home.stateVersion = "24.11";
    })
  ];
}
