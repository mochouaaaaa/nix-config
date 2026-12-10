{ den, ... }:
{
  den.schema.user.includes = [ den.aspects.home.ssh ];

  den.aspects.home.ssh = {

    homeManager =
      { mylib, ... }:
      {
        programs.ssh = {
          enable = true;
          enableDefaultConfig = false;
          includes = [ "~/.ssh/config.d/*.conf" ];

          settings = {
            "*" = {
              ForwardAgent = false;
              AddKeysToAgent = "no";
              Compression = false;
              ServerAliveInterval = 0;
              ServerAliveCountMax = 3;
              HashKnownHosts = false;
              UserKnownHostsFile = "~/.ssh/known_hosts";
              ControlMaster = "no";
              ControlPath = "~/.ssh/master-%r@%n:%p";
              ControlPersist = "no";
              ObscureKeystrokeTiming = "no";
            };

          };
        };

        home.activation.createSshConfigDir = mylib.hm.dag.entryAfter [ "writeBoundary" ] ''
          $DRY_RUN_CMD mkdir -p "$HOME/.ssh/config.d"
        '';
      };

  };

  den.aspects.home.ssh-github = {
    homeManager.programs.ssh.settings."github.com" = {
      hostname = "github.com";
      addKeysToAgent = "yes";
      identityFile = "~/.ssh/github";
    };
    hmDarwin.programs.ssh.settings."github.com".UseKeychain = "yes";
  };

}
