# Mochou Nix configuration tasks
# Usage:
#   just                 Show available recipes
#   just check           Evaluate flake outputs without building derivations
#   just eval            Evaluate the current platform's system configuration
#   just build           Build the current platform's system
#   just switch          Switch the current platform's system
#
# Select a host by its directory name under hosts/:
#   NH_HOST=<用户名>@<主机名> just switch

set shell := ["bash", "-cu"]

# Root directory of the Flake is always the directory containing this justfile.
FLAKE := justfile_directory()

# Default to the current username@hostname; NH_HOST can select another hosts/ entry.
HOST := env_var_or_default("NH_HOST", `id -un` + "@" + `hostname`)
VM := env_var_or_default("NH_VM", "microvm-test")

# These are only needed by configurations that intentionally allow
# unfree/insecure packages. They are passed to Nix commands with --impure.
NIX_ALLOW := "NIXPKGS_ALLOW_UNFREE=1 NIXPKGS_ALLOW_INSECURE=1"

# Show all recipes available on the current platform.
default:
    @just --list

# ---------------------------------------------------------------------------
# Repository / flake
# ---------------------------------------------------------------------------

# Display the Flake outputs and their evaluated descriptions.
[group('flake')]
show:
    NIX_CONFIG_CHECK=1 {{NIX_ALLOW}} nix flake show "{{FLAKE}}" --impure --all-systems

# Update flake.lock inputs to the versions selected by the current lock configuration.
[group('flake')]
lock:
    nix flake lock "{{FLAKE}}"

# Update every Flake input to its latest version allowed by the input declarations.
[group('flake')]
update:
    nix flake update "{{FLAKE}}"

# Update the inputs used by the NixOS/Linux configurations.
[group('flake')]
[linux]
update-platform:
    nix flake update "{{FLAKE}}" nixpkgs nixpkgs-stable home-manager nixos-wsl disko preservation

# Update the inputs used by the nix-darwin/macOS configurations.
[group('flake')]
[macos]
update-platform:
    nix flake update "{{FLAKE}}" nixpkgs-darwin nix-darwin home-manager-darwin

# Update the Plasma desktop manager input.
[group('flake')]
[linux]
update-desktop:
    nix flake update "{{FLAKE}}" plasma-manager

# List host names discovered under the Den class directories.
[group('flake')]
hosts:
    @find "{{FLAKE}}/hosts" -mindepth 1 -maxdepth 1 -type d -name '*@*' -printf '%f\n' | sort

# Print the selected host's Den modules across all classes.
[group('flake')]
host-config:
    @find "{{FLAKE}}/hosts/{{HOST}}" -type f -name '*.nix' -print | sort | while IFS= read -r file; do echo "--- $file"; sed -n '1,220p' "$file"; done

# ---------------------------------------------------------------------------
# Quality checks
# ---------------------------------------------------------------------------

# Format Nix files using the formatter configured by the Flake.
[group('quality')]
fmt:
    nix fmt "{{FLAKE}}"

# Check Nix formatting without modifying files.
[group('quality')]
fmt-check:
    find "{{FLAKE}}" -path "{{FLAKE}}/.git" -prune -o -path "{{FLAKE}}/.direnv" -prune -o -name '*.nix' -print0 | xargs -0 -r nixfmt --check

# Run statix and deadnix to detect common Nix issues and unused code.
[group('quality')]
lint:
    cd "{{FLAKE}}" && statix check .
    cd "{{FLAKE}}" && deadnix --fail .

# Evaluate Flake checks across all systems without building their derivations.
[group('quality')]
check:
    NIX_CONFIG_CHECK=1 {{NIX_ALLOW}} nix flake check "{{FLAKE}}" --no-build --impure --show-trace --all-systems

# Run Flake checks and build the derivations required by those checks.
[group('quality')]
check-build:
    {{NIX_ALLOW}} nix flake check "{{FLAKE}}" --impure --show-trace

# Run formatting, lint, and no-build Flake checks in sequence.
[group('quality')]
validate: fmt-check lint check

# Evaluate the selected host configuration for the current platform.
# Validate the selected host by evaluating its system toplevel derivation.
[group('quality')]
[linux]
[macos]
validate-hosts: eval

# ---------------------------------------------------------------------------
# System configuration
# ---------------------------------------------------------------------------

# Evaluate the selected NixOS toplevel and print its derivation path; do not build it.
[group('system')]
[linux]
eval:
    {{NIX_ALLOW}} nix eval "{{FLAKE}}#nixosConfigurations.\"{{HOST}}\".config.system.build.toplevel.drvPath" --impure --show-trace

# Evaluate the selected nix-darwin toplevel and print its derivation path; do not build it.
[group('system')]
[macos]
eval:
    {{NIX_ALLOW}} nix eval "{{FLAKE}}#darwinConfigurations.\"{{HOST}}\".config.system.build.toplevel.drvPath" --impure --show-trace

# Build the selected NixOS system generation without activating it.
[group('system')]
[linux]
build:
    {{NIX_ALLOW}} nh os build "{{FLAKE}}" -H "{{HOST}}" -- --impure

# Build the selected nix-darwin system generation without activating it.
[group('system')]
[macos]
build:
    {{NIX_ALLOW}} nh darwin build "{{FLAKE}}" -H "{{HOST}}" -- --impure

# Build and activate the selected NixOS configuration immediately.
[group('system')]
[linux]
switch:
    {{NIX_ALLOW}} nh os switch "{{FLAKE}}" -H "{{HOST}}" -- --impure

# Build and activate the selected nix-darwin configuration immediately.
[group('system')]
[macos]
switch:
    {{NIX_ALLOW}} nh darwin switch "{{FLAKE}}" -H "{{HOST}}" -- --impure

# Build the selected NixOS generation and make it the default for the next boot.
[group('system')]
[linux]
boot:
    {{NIX_ALLOW}} nh os boot "{{FLAKE}}" -H "{{HOST}}" -- --impure

# Activate the selected NixOS configuration temporarily for testing; it is not made the boot default.
[group('system')]
[linux]
test:
    {{NIX_ALLOW}} nh os test "{{FLAKE}}" -H "{{HOST}}" -- --impure

# Build and launch the selected MicroVM runner for testing without activating the host.
# Set NH_VM to choose another entry under microvm.vms.
[group('system')]
[linux]
vm:
    {{NIX_ALLOW}} nix run --impure "{{FLAKE}}#nixosConfigurations.\"{{HOST}}\".config.microvm.vms.\"{{VM}}\".evaluatedConfig.config.microvm.declaredRunner"

# Open the NixOS rebuild REPL with the selected host's configuration available.
[group('system')]
[linux]
repl:
    {{NIX_ALLOW}} nixos-rebuild repl --flake "{{FLAKE}}#{{HOST}}" --impure

# Open an interactive Nix REPL with this Flake loaded.
[group('system')]
[macos]
repl:
    {{NIX_ALLOW}} nix repl "{{FLAKE}}" --impure

# ---------------------------------------------------------------------------
# Remote deployment
# ---------------------------------------------------------------------------

# List deployable host types and Den host names.
[group('remote')]
deploy-nodes:
    { \
        nix eval --json "{{FLAKE}}#nixosConfigurations" --apply 'configs: builtins.filter (name: !(configs.${name}.config.wsl.enable or false)) (builtins.attrNames configs)' --impure | jq -r '.[] | "nixos\t\(.)"'; \
        nix eval --json "{{FLAKE}}#darwinConfigurations" --apply builtins.attrNames --impure | jq -r '.[] | "darwin\t\(.)"'; \
    } | sort

# Choose a deployable host interactively and deploy it with deploy-rs.
[group('remote')]
deploy:
    set -euo pipefail; \
    mapfile -t hosts < <( \
        { \
            nix eval --json "{{FLAKE}}#nixosConfigurations" --apply 'configs: builtins.filter (name: !(configs.${name}.config.wsl.enable or false)) (builtins.attrNames configs)' --impure | jq -r '.[] | "nixos\t\(.)"'; \
            nix eval --json "{{FLAKE}}#darwinConfigurations" --apply builtins.attrNames --impure | jq -r '.[] | "darwin\t\(.)"'; \
        } | sort \
    ); \
    if [ "${#hosts[@]}" -eq 0 ]; then \
        echo "No deployable hosts found." >&2; exit 1; \
    fi; \
    PS3="Select host to deploy: "; \
    select selection in "${hosts[@]}"; do \
        [ -n "$selection" ] || { echo "Invalid selection." >&2; continue; }; \
        host_name="${selection#*$'\t'}"; \
        node_name="${host_name#*@}"; \
        default_ip=$(nix eval --raw "{{FLAKE}}#deploy.nodes.\"${node_name}\".hostname" --impure); \
        read -r -p "Target IP/hostname [${default_ip}]: " target_ip; \
        target_ip="${target_ip:-$default_ip}"; \
        read -r -p "SSH port [22]: " target_port; \
        target_port="${target_port:-22}"; \
        if [[ ! "$target_port" =~ ^[0-9]{1,5}$ ]] || (( 10#$target_port < 1 || 10#$target_port > 65535 )); then \
            echo "Invalid SSH port: $target_port (expected 1-65535)." >&2; exit 1; \
        fi; \
        cd "{{FLAKE}}"; \
        {{NIX_ALLOW}} deploy --skip-checks --hostname "$target_ip" --ssh-opts="-p $target_port" ".#${node_name}.system"; \
        break; \
    done

# Install or reinstall the remote NixOS host; this runs nixos-anywhere and reformats the selected disk.
[group('remote')]
[linux]
remote_install ip port:
    INSTALL_HOST="root@{{ip}}" \
    INSTALL_SSH_PORT="{{port}}" \
    nix run "{{FLAKE}}#remote_install" --

# Keep the same positional arguments on both platforms.
# Linux deploy-rs uses SSH options for the requested port; Darwin builds
# directly on the remote NixOS store and activates the resulting toplevel.
# Deploy the remote NixOS system through deploy-rs using the supplied address and SSH port.
[group('remote')]
[linux]
remote_deploy ip="192.168.122.62" port="22":
    target_ip="{{ip}}"; target_ip="${target_ip#ip=}"; \
    target_port="{{port}}"; target_port="${target_port#port=}"; \
    cd "{{FLAKE}}" && deploy --skip-checks --hostname "$target_ip" --ssh-opts="-p $target_port" '.#remote.system'

# Build and dry-activate the remote NixOS deployment without switching it permanently.
[group('remote')]
[linux]
remote_deploy_dry ip="192.168.122.62" port="22":
    target_ip="{{ip}}"; target_ip="${target_ip#ip=}"; \
    target_port="{{port}}"; target_port="${target_port#port=}"; \
    cd "{{FLAKE}}" && deploy --skip-checks --hostname "$target_ip" --ssh-opts="-p $target_port" --dry-activate '.#remote.system'

# Build the remote NixOS toplevel on the target store over SSH, then activate it remotely.
[group('remote')]
[macos]
remote_deploy ip="192.168.122.62" port="22":
    set -euo pipefail; \
    target="mochou@{{ip}}"; \
    toplevel=$(NIX_SSHOPTS="-p {{port}}" {{NIX_ALLOW}} nix build \
        "{{FLAKE}}#nixosConfigurations.\"mochou@remote\".config.system.build.toplevel" \
        --eval-store auto \
        --store "ssh-ng://$target" \
        --impure \
        --no-link \
        --print-out-paths); \
    echo "Build completed: $toplevel"; \
    ssh -p "{{port}}" -t "$target" \
        "sudo nix-env --profile /nix/var/nix/profiles/system --set '$toplevel' && \
         sudo '$toplevel/bin/switch-to-configuration' switch"; \
    echo "Remote NixOS deployment completed."


# List available NixOS desktop modules and mark the module selected by the current host.
[group('nixos')]
[linux]
desktop:
    @nix eval --raw --apply 'modules: builtins.concatStringsSep "\\n" (builtins.filter (name: builtins.match "desktop\\\\.[^.]+$" name != null && name != "desktop.common") (builtins.attrNames modules))' "{{FLAKE}}#modules.nixos" | while IFS= read -r module || [ -n "$module" ]; do \
        if grep -RFl "self.modules.nixos.\"$module\"" "{{FLAKE}}/hosts/{{HOST}}" >/dev/null; then \
            printf '%s  (current)\\n' "$module"; \
        else \
            printf '%s\\n' "$module"; \
        fi; \
    done

# ---------------------------------------------------------------------------
# Home Manager
# ---------------------------------------------------------------------------

# Home Manager is activated as part of the NixOS switch in this architecture.
# Restart the current user's Home Manager systemd service.
[group('home-manager')]
[linux]
hm-restart:
    sudo systemctl restart "home-manager-$(id -un).service"

# Show the current user's Home Manager systemd service status.
[group('home-manager')]
[linux]
hm-status:
    systemctl status "home-manager-$(id -un).service" --no-pager

# Show the latest 150 log lines for the current user's Home Manager service.
[group('home-manager')]
[linux]
hm-logs:
    journalctl -u "home-manager-$(id -un).service" -b --no-pager -n 150

# ---------------------------------------------------------------------------
# Store maintenance
# ---------------------------------------------------------------------------

# Collect garbage older than seven days from both the user and system profiles.
[group('store')]
gc:
    nix-collect-garbage --delete-older-than 7d
    sudo nix-collect-garbage --delete-older-than 7d

# Collect garbage older than seven days from the current user's profile.
[group('store')]
gc-user:
    nix-collect-garbage --delete-older-than 7d

# Collect garbage older than seven days from the system profile (requires sudo).
[group('store')]
gc-system:
    sudo nix-collect-garbage --delete-older-than 7d

# List automatic Nix garbage-collector roots.
[group('store')]
gc-roots:
    ls -lah /nix/var/nix/gcroots/auto/

# Verify the integrity of all paths in the Nix store.
[group('store')]
store-verify:
    nix store verify --all

# Deduplicate identical files in the Nix store to reclaim disk space.
[group('store')]
store-optimize:
    nix store optimise

# ---------------------------------------------------------------------------
# Development / secrets
# ---------------------------------------------------------------------------

# Generate Mermaid source and SVG aspect-reference diagrams for every configured host.
[group('docs')]
diagrams:
    set -euo pipefail; \
    output_dir="{{FLAKE}}/docs/diagrams"; \
    mkdir -p "$output_dir"; \
    diagram_names=$(nix eval --raw --apply 'diagrams: builtins.concatStringsSep "\n" (builtins.filter (name: builtins.match ".*-aspects$" name != null) (builtins.attrNames diagrams))' "{{FLAKE}}#diagrams"); \
    renderer=$(nix build "{{FLAKE}}#mmdc" --no-link --print-out-paths); \
    for name in $diagram_names; do \
        source="$output_dir/$name.mmd"; \
        image="$output_dir/$name.svg"; \
        nix eval --raw "{{FLAKE}}#diagrams.\"$name\"" > "$source"; \
        "$renderer/bin/mmdc" --input "$source" --output "$image"; \
    done

# Enter the general development shell defined by this Flake.
[group('devShell')]
dev:
    nix develop "{{FLAKE}}"

# Enter the dedicated Agenix environment with age and agenix-rekey available.
[group('devShell')]
agenix:
    nix develop "{{FLAKE}}#agenix"

