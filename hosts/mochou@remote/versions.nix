{
  host.system = "x86_64-linux";

  nixos.system.stateVersion = "26.05";

  includes = [
    (_: {
      homeManager.home.stateVersion = "26.05";
    })
  ];
}
