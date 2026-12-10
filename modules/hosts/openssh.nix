{

  den.aspects.openssh = {

    persist.files = [
      {
        file = "/etc/ssh/ssh_host_rsa_key";
        how = "symlink";
        inInitrd = true;
        configureParent = true;
      }
      {
        file = "/etc/ssh/ssh_host_rsa_key.pub";
        how = "symlink";
        inInitrd = true;
        configureParent = true;
      }
      {
        file = "/etc/ssh/ssh_host_ed25519_key";
        how = "symlink";
        inInitrd = true;
        configureParent = true;
      }
      {
        file = "/etc/ssh/ssh_host_ed25519_key.pub";
        how = "symlink";
        inInitrd = true;
        configureParent = true;
      }
    ];

    os = { lib, ... }: {
      services.openssh.enable = lib.mkDefault true;
    };

    nixos = {
      services.openssh = {
        settings = {
          PermitRootLogin = "yes";
          PubkeyAuthentication = "yes";

          PasswordAuthentication = true;
          KbdInteractiveAuthentication = true;
          X11Forwarding = false;

          UsePAM = true;
        };
      };

      programs.ssh.startAgent = false;

    };
  };

}
