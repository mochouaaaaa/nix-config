{
  host.system = "x86_64-darwin";

  darwin.system.stateVersion = 6;

  includes = [
    (_: {
      homeManager.home.stateVersion = "24.11";
    })
  ];
}
