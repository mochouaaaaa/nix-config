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

set shell := ["bash", "-euo", "pipefail", "-c"]

# Root directory of the Flake is always the directory containing this justfile.
FLAKE := justfile_directory()

# Default to the current username@hostname; NH_HOST can select another hosts/ entry.
HOST := env_var_or_default("NH_HOST", `id -un` + "@" + `hostname`)
VM_HOST := env_var_or_default("NH_VM_HOST", HOST)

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
    nix flake update --flake "{{FLAKE}}"

# Update the inputs used by the NixOS/Linux configurations.
[group('flake')]
[linux]
update-platform:
    nix flake update --flake "{{FLAKE}}" nixpkgs nixpkgs-stable home-manager nixos-wsl disko preservation

# Update the inputs used by the nix-darwin/macOS configurations.
[group('flake')]
[macos]
update-platform:
    nix flake update --flake "{{FLAKE}}" nixpkgs-darwin nix-darwin home-manager-darwin

# Update the Plasma desktop manager input.
[group('flake')]
[linux]
update-desktop:
    nix flake update --flake "{{FLAKE}}" plasma-manager

# List host directories.
[group('flake')]
hosts:
    @for host_dir in "{{FLAKE}}"/hosts/*/*@*/; do \
        if [ -d "$host_dir" ]; then basename "$host_dir"; fi; \
    done | sort

# Print the selected host's Den modules across all classes.
[group('flake')]
host-config:
    @for host_dir in "{{FLAKE}}"/hosts/*/"{{HOST}}"; do \
        if [ -d "$host_dir" ]; then rg --files "$host_dir" -g '*.nix'; fi; \
    done | sort | while IFS= read -r file; do echo "--- $file"; sed -n '1,220p' "$file"; done

# ---------------------------------------------------------------------------
# Quality checks
# ---------------------------------------------------------------------------

# Format Nix files using the formatter configured by the Flake.
[group('quality')]
fmt:
    nix fmt "{{FLAKE}}" -- --no-cache

# Run the Flake's formatting check without modifying files.
[group('quality')]
fmt-check:
    system=$(nix eval --impure --raw --expr builtins.currentSystem); \
    nix build "{{FLAKE}}#checks.$system.treefmt" --no-link

# Run statix and deadnix to detect common Nix issues and unused code.
[group('quality')]
lint:
    cd "{{FLAKE}}" && statix check .
    cd "{{FLAKE}}" && deadnix --fail .

# Evaluate Flake checks across all systems without building their derivations.
[group('quality')]
check:
    {{NIX_ALLOW}} nix flake check "{{FLAKE}}" --no-build --impure --show-trace --all-systems

# Run Flake checks and build the derivations required by those checks.
[group('quality')]
check-build:
    {{NIX_ALLOW}} nix flake check "{{FLAKE}}" --impure --show-trace

# Run formatting, lint, and no-build Flake checks in sequence.
[group('quality')]
validate: fmt-check lint check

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

# Run the selected host's MicroVM runner. Set NH_VM_HOST to select an independent guest.
[group('system')]
[linux]
vm:
    {{NIX_ALLOW}} nix run --impure "{{FLAKE}}#nixosConfigurations.\"{{VM_HOST}}\".config.system.build.microvmRunner"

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

# List deployment nodes defined by the Flake.
[group('remote')]
deploy-nodes:
    @env {{NIX_ALLOW}} nix eval --json "{{FLAKE}}#deploy.nodes" --impure --apply builtins.attrNames | jq -r '.[]'

# Deploy a selected node. Use mode dry to run dry-activate.
[group('remote')]
[script("bash", "-euo", "pipefail")]
deploy $node="" $ip="" $port="" $mode="switch":
    ip="${ip#ip=}"
    port="${port#port=}"
    mode="${mode#mode=}"
    case "$mode" in
        switch|dry) ;;
        *)
            printf 'Invalid deployment mode: %s (expected switch or dry).\n' "$mode" >&2
            exit 1
            ;;
    esac

    interactive=false
    if [[ -z "$node" ]]; then
        interactive=true
        entries=$(just --justfile "{{FLAKE}}/justfile" deploy-nodes)
        if [[ -z "$entries" ]]; then
            echo "No deployable hosts found." >&2
            exit 1
        fi

        nodes=()
        while IFS= read -r entry; do
            nodes+=("$entry")
        done <<< "$entries"

        PS3="Select host to deploy: "
        select node in "${nodes[@]}"; do
            if [[ -n "$node" ]]; then
                break
            fi
            echo "Invalid selection." >&2
        done
        [[ -n "$node" ]] || exit 1
    fi

    if [[ ! "$node" =~ ^[a-zA-Z0-9_-]+$ ]]; then
        printf 'Invalid deployment node: %s\n' "$node" >&2
        exit 1
    fi
    target_json=$({{NIX_ALLOW}} nix eval --json "{{FLAKE}}#lib.deploymentTargets" --impure | jq -ce --arg node "$node" '.[$node] // error("Unknown deployment node: " + $node)')
    default_ip=$(jq -r '.hostname' <<< "$target_json")
    default_port=$(jq -r '.port' <<< "$target_json")
    target_class=$(jq -r '.class' <<< "$target_json")

    if [[ "$interactive" == true ]]; then
        read -r -p "Target IP/hostname [$default_ip]: " ip
        read -r -p "SSH port [$default_port]: " port
    fi
    ip="${ip:-$default_ip}"
    port="${port:-$default_port}"
    if [[ ! "$port" =~ ^[0-9]{1,5}$ ]] || (( 10#$port < 1 || 10#$port > 65535 )); then
        printf 'Invalid SSH port: %s (expected 1-65535).\n' "$port" >&2
        exit 1
    fi
    port=$((10#$port))

    if [[ "{{os()}}" == macos && "$target_class" == nixos ]]; then
        # Cross-platform builds use the registered host's remote Nix store.
        build_user=$(jq -r '.buildUser' <<< "$target_json")
        toplevel_attr=$(jq -r '.toplevel' <<< "$target_json")
        target="$build_user@$ip"
        toplevel=$(NIX_SSHOPTS="-p $port" {{NIX_ALLOW}} nix build \
            "{{FLAKE}}#$toplevel_attr" \
            --eval-store auto --store "ssh-ng://$target" --impure --no-link --print-out-paths)
        printf 'Build completed: %s\n' "$toplevel"
        if [[ "$mode" == dry ]]; then
            ssh -p "$port" -t -- "$target" "sudo '$toplevel/bin/switch-to-configuration' dry-activate"
        else
            ssh -p "$port" -t -- "$target" \
                "sudo nix-env --profile /nix/var/nix/profiles/system --set '$toplevel' && sudo '$toplevel/bin/switch-to-configuration' switch"
        fi
    else
        deploy_args=(--skip-checks --hostname="$ip" --ssh-opts="-p $port")
        if [[ "$mode" == dry ]]; then
            deploy_args+=(--dry-activate)
        fi
        cd "{{FLAKE}}"
        if command -v deploy >/dev/null; then
            {{NIX_ALLOW}} deploy "${deploy_args[@]}" ".#$node.system" -- --impure
        else
            {{NIX_ALLOW}} nix develop "{{FLAKE}}#deploy" --command deploy "${deploy_args[@]}" ".#$node.system" -- --impure
        fi
    fi

# Install a registered NixOS configuration; nixos-anywhere reformats the selected disk.
[group('remote')]
[linux]
[macos]
remote_install configuration ip port:
    INSTALL_CONFIGURATION="{{configuration}}" \
    INSTALL_HOST="root@{{ip}}" \
    INSTALL_SSH_PORT="{{port}}" \
    nix run "{{FLAKE}}#remote_install" --

# List Den desktop profiles and mark those enabled for the selected NixOS host.
[group('nixos')]
[linux]
desktop:
    @nix eval --json --impure "{{FLAKE}}#lib.desktopProfiles" | jq -r --arg host "{{HOST}}" '(.enabled[$host] // error("Unknown NixOS host: " + $host)) as $enabled | .available[] as $name | $name + (if ($enabled | index($name)) != null then "  (current)" else "" end)'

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

# Enter the general development shell defined by this Flake.
[group('devShell')]
dev:
    nix develop "{{FLAKE}}"

# Enter the dedicated Agenix environment with age and agenix-rekey available.
[group('devShell')]
agenix:
    nix develop "{{FLAKE}}#agenix"

