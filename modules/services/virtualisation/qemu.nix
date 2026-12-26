{ den, ... }:
{
  den.aspects.services.virtualisation.qemu = {

    desktop-window-settings = [
      {
        id = ".virt-manager-wrapped";
        floating = true;
      }
    ];

    includes = [
      ({ user, ... }: {
        nixos.users.users.${user.userName} = {
          extraGroups = [ "libvirtd" ];
        };
      })
      (den.lib.policy.when ({ hasAspect, ... }: hasAspect den.aspects.profiles.desktop.session) {
        homeManager =
          { lib, pkgs, ... }:
          lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
            home.packages = [
              pkgs.virt-manager
              pkgs.virt-viewer
            ];
            dconf.settings."org/virt-manager/virt-manager/connections" = {
              autoconnect = [ "qemu:///system" ];
              uris = [ "qemu:///system" ];
            };
          };
      })
    ];

    persist.directories = [ "/var/lib/libvirt" ];

    nixos =
      {
        pkgs,
        ...
      }:
      {

        environment.systemPackages = with pkgs; [
          swtpm
          # 如果需要跑非 x86_64 架构，才加 qemu；否则 qemu_kvm 已够
          # qemu
        ];

        networking.firewall.trustedInterfaces = [
          "virbr0"
        ];

        virtualisation = {
          spiceUSBRedirection.enable = true;
          libvirtd = {
            enable = true;
            qemu = {
              package = pkgs.qemu;
              runAsRoot = false;
              swtpm.enable = true;
              vhostUserPackages = [ pkgs.virtiofsd ];
            };
            onShutdown = "suspend";
          };
        };

      };
  };

}
