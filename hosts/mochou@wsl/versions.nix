{
  host = {
    system = "x86_64-linux";
    wsl.enable = true;
  };

  nixos.system.stateVersion = "25.05";

  includes = [
    (_: {
      homeManager.home.stateVersion = "24.11";
    })
  ];
}
