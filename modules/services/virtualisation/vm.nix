{ inputs, ... }:
{
  den.aspects = {
    virtualisation.provides.vm = { user, ... }: {
      includes = [
      ];

      nixos =
        {
          inputs,
          host,
          lib,
          pkgs,
          ...
        }:
        let
          vmConfig = {
            # The VM is built on the host, so force the guest Home Manager user
            # to use the flake-pinned dotfiles input instead of host-local paths.
            home-manager.users.${user.userName} = {
              profiles.dotfiles = lib.mkForce inputs.dotfiles;
            };
            home-manager.useUserPackages = lib.mkForce true;

            programs.hyprland.enable = lib.mkForce false;
            services.xserver.enable = lib.mkForce false;
            services.displayManager.noctalia-greeter.enable = lib.mkForce false;

            environment.systemPackages = [ pkgs.bat ];

            fonts.packages = with pkgs; [
              noto-fonts-cjk-sans
              source-han-sans
              source-han-serif
            ];

            # The guest uses the host's already-decrypted Agenix secrets.
            # A dedicated host-side virtiofsd exports them read-only through a
            # root-owned socket, preserving the host secrets' root:root 0400 mode.
            age.enable = lib.mkForce false;
            virtualisation.qemu.options = [
              "-chardev socket,id=agenix,path=/run/agenix-virtiofsd.sock"
              "-device vhost-user-fs-pci,chardev=agenix,tag=agenix"
            ];
            virtualisation.fileSystems."/run/agenix" = {
              device = "agenix";
              fsType = "virtiofs";
              neededForBoot = true;
              options = [ "ro" ];
            };

            # Disko generates swapDevices from the 10 GiB swap partition.
            # Do not override it here, otherwise the guest will not activate swap.

            # Keep the same ephemeral root model as the host, without using
            # the host's physical root partition.
            # qemu-vm derives guest fileSystems from virtualisation.fileSystems.
            # With useDefaultFilesystems disabled, declare the tmpfs root here.
            virtualisation.fileSystems."/" = {
              device = "tmpfs";
              fsType = "tmpfs";
              options = [
                "relatime"
                "mode=755"
              ];
            };
          };
        in
        {
          imports = [ inputs.disko.nixosModules.disko ];

          # Run the Agenix export daemon as root, without relaxing the permissions
          # of the host's decrypted secrets. The socket is connectable only by the
          # VM launcher user; virtiofsd itself exports the tree read-only.
          systemd.sockets.agenix-virtiofsd = {
            wantedBy = [ "sockets.target" ];
            socketConfig = {
              ListenStream = "/run/agenix-virtiofsd.sock";
              SocketUser = user.userName;
              SocketGroup = user.userName;
              SocketMode = "0600";
              RemoveOnStop = true;
            };
          };

          systemd.services.agenix-virtiofsd = {
            description = "Read-only virtiofs export of host Agenix secrets";
            serviceConfig = {
              ExecStart = pkgs.writeShellScript "agenix-virtiofsd" ''
                exec ${pkgs.virtiofsd}/bin/virtiofsd --fd=3 \
                  --shared-dir="$(${pkgs.coreutils}/bin/readlink -f /run/agenix)" \
                  --readonly --sandbox=none --seccomp=none --cache=never \
                  --no-announce-submounts \
                  --translate-uid=host:65534:0:1 \
                  --translate-gid=host:65534:0:1
              '';
              User = "root";
              Group = "root";
              Restart = "on-failure";
              RestartSec = "1s";
            };
          };

          # Disko's device definition belongs to the host module configuration.
          # Disable its automatic fileSystems generation here: these devices are
          # only used by vmVariantWithDisko to create an isolated VM disk image.
          disko = {
            enableConfig = false;
            tests.efi = true;

            # Extra configuration is imported by Disko's vmVariantWithDisko.
            # Keep host-side port forwarding here so it reaches the generated VM.
            tests.extraConfig.virtualisation.forwardPorts = [
              {
                from = "host";
                host.address = "127.0.0.1";
                host.port = 2223;
                guest.port = 22;
              }
            ];

            devices.disk.main = {
              type = "disk";
              device = "/dev/vda";
              imageSize = "32G";

              content = {
                type = "gpt";
                partitions = {
                  ESP = {
                    priority = 1;
                    name = "ESP";
                    start = "1M";
                    end = "1025M";
                    type = "EF00";
                    content = {
                      type = "filesystem";
                      format = "vfat";
                      mountpoint = "/boot";
                      mountOptions = [ "umask=0077" ];
                    };
                  };

                  swap = {
                    size = "10G";
                    content = {
                      type = "swap";
                    };
                  };

                  root = {
                    size = "100%";
                    content = {
                      type = "btrfs";
                      extraArgs = [ "-f" ];
                      subvolumes = {
                        # Mount the Btrfs top-level subvolume for filesystem
                        # administration, snapshots, and send/receive operations.
                        "/" = {
                          mountpoint = "/btr_pool";
                          mountOptions = [ "subvolid=5" ];
                        };

                        "/nix" = {
                          mountpoint = "/nix";
                          mountOptions = [
                            "noatime"
                            "compress-force=zstd"
                          ];
                        };

                        "/@rootfs" = {
                          mountpoint = host.settings.preservation.persistencePath;
                          mountOptions = [
                            "noatime"
                            "compress-force=zstd"
                          ];
                        };

                        "/@home" = {
                          mountpoint = "${host.settings.preservation.persistencePath}/home";
                          mountOptions = [
                            "noatime"
                            "compress-force=zstd"
                          ];
                        };

                        "/@var" = {
                          mountpoint = "${host.settings.preservation.persistencePath}/var";
                          mountOptions = [
                            "noatime"
                            "compress-force=zstd"
                          ];
                        };
                      };
                    };
                  };
                };
              };
            };
          };

          # Apply the VM-specific configuration as one module. Avoid a shallow
          # attrset merge here: it would replace vmConfig.virtualisation entirely.
          virtualisation.vmVariantWithDisko = vmConfig;
        };
    };
  };

  # Follow Den's VM workflow: expose the selected host's VM as `nix run .#vm`.
  perSystem =
    { pkgs, ... }:
    let
      host = inputs.self.nixosConfigurations."mochou@nixos".config;
    in
    {
      packages.vm = pkgs.writeShellApplication {
        name = "vm";
        text = ''
          exec ${host.system.build.vmWithDisko}/bin/disko-vm "$@"
        '';
      };
    };
}
