{
  host.settings.agenix = {
    nixosHostPubkey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAHr1vGyGMSH/p7w+vAJIgvrr+z9TPvAfJJMJh1v+SUx";
    homeManagerHostPubkey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIECNEOhSUgaHrFy8WYaHcFTTyeBDaS2bNXj/mE7RCkGo";
    secrets.nixos.home_wifi_pwd.rekeyFile = ./home_wifi_pwd.age;
  };

  nixos = { config, ... }: {
    networking.networkmanager.ensureProfiles.environmentFiles = [
      config.age.secrets.home_wifi_pwd.path
    ];
  };
}
