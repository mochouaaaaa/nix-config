{ den, ... }:
let
  sshClasses = {
    homeManager =
      { lib, ... }:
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

            "github.com" = {
              hostname = "github.com";
              addKeysToAgent = "yes";
              identityFile = "~/.ssh/github";
            };
          };
        };

        home.activation.createSshConfigDir = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
          $DRY_RUN_CMD mkdir -p "$HOME/.ssh/config.d"
        '';
      };

    hmDarwin.programs.ssh.settings."github.com".UseKeychain = "yes";
  };
in
{
  den.aspects.ssh-client = sshClasses // {
    includes = [ den.aspects.hm-platforms ];
  };

  den.aspects.host.ssh = {
    includes = [ den.aspects.hm-platforms ];
    provides.to-users.homeManager = sshClasses.homeManager;
    provides.to-users.hmDarwin = sshClasses.hmDarwin;
  };

  den.schema.home.includes = [ den.aspects.ssh-client ];
}
