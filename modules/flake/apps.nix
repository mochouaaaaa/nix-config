{
  inputs,
  self,
  den,
  lib,
  withSystem,
  ...
}:
{
  flake-file.inputs.nixos-anywhere = {
    url = "github:nix-community/nixos-anywhere";
    inputs.nixpkgs.follows = "nixpkgs";
  };
  flake-file.inputs.disko = {
    url = "github:nix-community/disko/348768c1b765fa1b781e72f46e133c6dad1af597";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.aspects.remote-install.settings.enable =
    lib.mkEnableOption "destructive installation with nixos-anywhere";

  den.aspects.remote-install.apps =
    { system, ... }:
    withSystem system (
      { pkgs, ... }:
      let
        # Do not offer ordinary desktops, WSL or guests as disk installation targets.
        hosts = lib.concatMap builtins.attrValues (builtins.attrValues den.hosts);
        installable = builtins.filter (
          host:
          host.class == "nixos"
          && host.settings.remote-install.enable
          && !(host.wsl.enable or false)
          && builtins.length host.intoAttr == 2
          && builtins.head host.intoAttr == "nixosConfigurations"
        ) hosts;
        configurations = map (host: builtins.elemAt host.intoAttr 1) installable;
        nixosAnywhere = inputs.nixos-anywhere.packages.${system}.nixos-anywhere;

        remoteInstall = pkgs.writeShellApplication {
          name = "remote_install";
          runtimeInputs = [
            nixosAnywhere
            pkgs.jq
            pkgs.openssh
            pkgs.gawk
            pkgs.coreutils
          ];
          text = ''
            configuration="''${INSTALL_CONFIGURATION:?Set INSTALL_CONFIGURATION to a registered NixOS host}"
            target_host="''${INSTALL_HOST:?Set INSTALL_HOST to the target SSH address}"
            if ! jq -e --arg configuration "$configuration" 'index($configuration) != null' \
              ${pkgs.writeText "install-configurations.json" (builtins.toJSON configurations)} >/dev/null; then
              printf 'Remote installation is not enabled for configuration: %s\n' "$configuration" >&2
              exit 1
            fi

            if [[ "$target_host" == -* || "$target_host" =~ [[:space:]] ]]; then
              printf 'Invalid target SSH address.\n' >&2
              exit 1
            fi

            # Resolve the effective SSH port from ssh_config unless explicitly overridden.
            ssh_config="$(ssh -G "$target_host")"
            ssh_port="''${INSTALL_SSH_PORT:-$(awk '$1 == "port" { print $2; exit }' <<< "$ssh_config")}"
            post_kexec_ssh_port="''${INSTALL_POST_KEXEC_SSH_PORT:-$ssh_port}"

            for port in "$ssh_port" "$post_kexec_ssh_port"; do
              if [[ ! "$port" =~ ^[0-9]{1,5}$ ]] || (( 10#$port < 1 || 10#$port > 65535 )); then
                printf 'Invalid SSH port: %s\n' "$port" >&2
                exit 1
              fi
            done

            ssh_args=(-p "$ssh_port")

            printf '\nWARNING: nixos-anywhere will repartition and format the target disk.\n'
            printf 'Configuration: %s\n' "$configuration"
            printf 'Target: %s\n' "$target_host"
            printf 'SSH port: %s\n' "$ssh_port"
            printf 'Post-kexec SSH port: %s\n' "$post_kexec_ssh_port"
            printf 'This destroys existing data on the target machine.\n\n'
            read -r -p "Type the target host exactly to continue: " confirmation
            if [[ "$confirmation" != "$target_host" ]]; then
              printf 'Confirmation did not match; installation cancelled.\n' >&2
              exit 1
            fi

            printf '\nDetecting disks on %s...\n' "$target_host"
            disk_info="$(
              ssh "''${ssh_args[@]}" "$target_host" \
                'lsblk --json --nodeps --paths --output PATH,SIZE,MODEL,TYPE' |
                jq -r '.blockdevices[] | select(.type == "disk") | [.path, .size, (.model // "")] | @tsv'
            )"

            if [[ -z "$disk_info" ]]; then
              printf 'No disks were detected on the target host. Installation cancelled.\n' >&2
              exit 1
            fi

            mapfile -t disks <<< "$disk_info"
            printf '\nAvailable disks:\n'
            for index in "''${!disks[@]}"; do
              IFS=$'\t' read -r device size model <<< "''${disks[$index]}"
              printf '  %d) %-24s %-10s %s\n' "$((index + 1))" "$device" "$size" "$model"
            done

            read -r -p "Select the disk to erase [1-''${#disks[@]}]: " disk_selection
            if [[ ! "$disk_selection" =~ ^[1-9][0-9]{0,8}$ ]] ||
              (( disk_selection < 1 || disk_selection > ''${#disks[@]} )); then
              printf 'Invalid disk selection; installation cancelled.\n' >&2
              exit 1
            fi

            IFS=$'\t' read -r selected_device selected_size selected_model \
              <<< "''${disks[$((disk_selection - 1))]}"

            disk_id="$(
              printf '%s\n' "$selected_device" |
                ssh "''${ssh_args[@]}" "$target_host" '
                  read -r selected_device
                  for id in /dev/disk/by-id/*; do
                    [ -L "$id" ] || continue
                    [ "$(readlink -f "$id")" = "$selected_device" ] || continue
                    case "$id" in *-part[0-9]*) continue ;; esac
                    printf "%s\n" "$id"
                  done | sort | head -n1
                '
            )"

            if [[ -n "$disk_id" ]]; then
              disk_device="$disk_id"
            else
              printf '\nWARNING: no /dev/disk/by-id link found; using %s.\n' "$selected_device" >&2
              disk_device="$selected_device"
            fi

            printf '\nSelected disk:\n'
            printf '  Device: %s\n  Size:   %s\n  Model:  %s\n' \
              "$disk_device" "$selected_size" "$selected_model"
            printf '\nALL DATA ON THIS DISK WILL BE DESTROYED.\n'
            read -r -p "Type the disk path exactly to continue: " disk_confirmation
            if [[ "$disk_confirmation" != "$disk_device" ]]; then
              printf 'Disk confirmation did not match; installation cancelled.\n' >&2
              exit 1
            fi

            export INSTALL_DISK_DEVICE="$disk_device"

            nixos_anywhere_args=(
              --option pure-eval false
              --option eval-cache false
              --flake "${self.outPath}#$configuration"
              --target-host "$target_host"
              --ssh-port "$ssh_port"
              --post-kexec-ssh-port "$post_kexec_ssh_port"
            )

            exec nixos-anywhere "''${nixos_anywhere_args[@]}" "$@"
          '';
        };
      in
      lib.optionalAttrs
        (builtins.elem system [
          "x86_64-linux"
          "aarch64-linux"
        ])
        {
          remote_install = {
            type = "app";
            program = "${remoteInstall}/bin/remote_install";
            meta.description = "Install a registered NixOS host using nixos-anywhere";
          };
        }
    );

  den.schema.flake-system.includes = [ den.aspects.remote-install ];
}
