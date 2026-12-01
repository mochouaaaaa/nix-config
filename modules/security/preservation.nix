{
  den,
  inputs,
  ...
}:
{

  den.aspects.preservation = { user, host }: {

    includes = [
      den.aspects.preservation.collect
    ];

    nixos =
      {
        config,
        ...
      }:
      {

        imports = [ inputs.preservation.nixosModules.default ];

        preservation.enable = true;

        # Keep /etc writable while the root filesystem is ephemeral.
        system.etc.overlay.enable = true;
        system.nixos-init.enable = config.system.etc.overlay.enable;
        services.userborn.enable = config.system.etc.overlay.enable;

        systemd.tmpfiles.settings.preservation =
          let
            permission = {
              user = user.userName;
              group = "users";
              mode = "0755";
            };
          in
          {
            "/home/${user.userName}/.config".d = permission;
            "/home/${user.userName}/.cache".d = permission;
            "/home/${user.userName}/.local".d = permission;
            "/home/${user.userName}/.local/share".d = permission;
            "/home/${user.userName}/.local/state".d = permission;
            "/home/${user.userName}/.local/state/nix".d = permission;
          };

        systemd.suppressedSystemUnits = [ "systemd-machine-id-commit.service" ];

        systemd.services.systemd-machine-id-commit = {
          unitConfig.ConditionPathIsMountPoint = [
            ""
            "${host.settings.preservation.persistencePath}/etc/machine-id"
          ];
          serviceConfig.ExecStart = [
            ""
            "systemd-machine-id-setup --commit --root ${host.settings.preservation.persistencePath}"
          ];
        };

      };

    persist.directories = [
      "/var/lib/sbctl"
      # system-core
      {
        directory = "/var/lib/nixos";
        inInitrd = true;
      }
      "/var/lib/systemd"

      # network
      "/var/lib/tailscale"
      "/var/lib/NetworkManager"
      "/var/lib/iwd"
      "/var/lib/bluetooth"

    ];

    persist.files = [
      {
        file = "/etc/machine-id";
        inInitrd = true;
      }
    ];

    persistHome.directories = [
      ".icons"

      # XDG Directories
      "Downloads"
      "Music"
      "Pictures"
      "Public"
      "Documents"
      "Videos"
      "tmp"

      # Code Projects
      "Code"
      "nix"

      # dotfile
      ".config/dotfile"
      ".tmux"

      # Nix / Home Manager Profiles
      # ".local/state/home-manager"
      # ".local/state/nix/profiles"
      # ".local/share/nix"
      # ".cache/nix"
      # ".cache/nixpkgs-review"

      ".wakatime"
      ".local/bin"

      ".local/share/zsh"
      {
        directory = ".config/agenix";
        mode = "0700";
      }
      {
        directory = ".gnupg";
        mode = "0700";
      }
      {
        directory = ".ssh";
        mode = "0700";
      }
      {
        directory = ".pki";
        mode = "0700";
      }
      ".cache/cliphist"
    ];
    persistHome.files = [ ];
  };

}
