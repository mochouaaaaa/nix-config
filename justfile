set shell := ["bash", "-euo", "pipefail", "-c"]

# Root directory of the Flake is always the directory containing this justfile.
ROOT := justfile_directory()

# Default to the current username@hostname; NH_HOST can select another hosts/ entry.
HOST := env_var_or_default("NH_HOST", `id -un` + "@" + `hostname`)
VM_HOST := env_var_or_default("NH_VM_HOST", HOST)
HOST_PACKAGE := replace_regex(HOST, '^[^@]*@', '')
SYSTEM_CONFIGS := if os() == "macos" { "darwinConfigurations" } else { "nixosConfigurations" }

# These are only needed by configurations that intentionally allow
# unfree/insecure packages. They are passed to Nix commands with --impure.
NIX_ALLOW := "NIXPKGS_ALLOW_UNFREE=1 NIXPKGS_ALLOW_INSECURE=1"

# Show all recipes available on the current platform.
default:
    @just --list

# Display the Flake outputs and their evaluated descriptions.
[group('flake')]
show:
    NIX_CONFIG_CHECK=1 {{NIX_ALLOW}} nix flake show "{{ROOT}}" --impure --all-systems

# Refresh the selected platform's followed nixpkgs input.
[group('flake')]
[script("bash", "-eu")]
lock $platform="all":
    case "$platform" in
        linux|darwin) inputs=("$platform/nixpkgs") ;;
        all) inputs=(linux/nixpkgs darwin/nixpkgs) ;;
        *) echo "usage: just lock [all|linux|darwin]" >&2; exit 2 ;;
    esac
    nix flake update --flake "{{ROOT}}" "${inputs[@]}"

# Update every Flake input to its latest version allowed by the input declarations.
[group('flake')]
update:
    nix flake update --flake "{{ROOT}}"

# Update one or more root or nested inputs, e.g. just update-input den linux/umbriel.
[group('flake')]
[positional-arguments]
update-input +inputs:
    nix flake update --flake "{{ROOT}}" "$@"

# Refresh the current platform's input tree, including added or removed inputs.
[group('flake')]
update-platform: (update-input (if os() == "macos" { "darwin" } else { "linux" }))

# Update the shared nixpkgs, Home Manager, and Den inputs.
[group('flake')]
update-common: (update-input "nixpkgs" "home-manager" "den")

# Update the Linux KDE input.
[group('flake')]
[linux]
update-desktop: (update-input "linux/nextxkde")

# List host directories.
[group('flake')]
hosts:
    @for host_dir in "{{ROOT}}"/hosts/*/*@*/; do \
        if [ -d "$host_dir" ]; then basename "$host_dir"; fi; \
    done | sort

# Print the selected host's Den modules across all classes.
[group('flake')]
host-config:
    @for host_dir in "{{ROOT}}"/hosts/*/"{{HOST}}"; do \
        if [ -d "$host_dir" ]; then rg --files "$host_dir" -g '*.nix'; fi; \
    done | sort | while IFS= read -r file; do echo "--- $file"; sed -n '1,220p' "$file"; done

# Format every Nix file in the repository.
[group('quality')]
fmt:
    find "{{ROOT}}" -type f -name '*.nix' -not -path '*/.git/*' -print0 | xargs -0 nixfmt

# Run the Flake's formatting check without modifying files.
[group('quality')]
fmt-check:
    system=$(nix eval --impure --raw --expr builtins.currentSystem); \
    nix build "{{ROOT}}#checks.$system.treefmt" --no-update-lock-file --no-link

# Run statix and deadnix to detect common Nix issues and unused code.
[group('quality')]
lint:
    cd "{{ROOT}}" && statix check .
    cd "{{ROOT}}" && deadnix --fail .

[positional-arguments]
_flake-check *flags:
    {{NIX_ALLOW}} nix flake check "{{ROOT}}" --no-update-lock-file --impure --show-trace --all-systems "$@"

_den-tests:
    {{NIX_ALLOW}} nix eval "{{ROOT}}#lib.denTests" --json --impure --show-trace

# Evaluate all systems and Den tests.
[group('quality')]
check: (_flake-check "--no-build") _den-tests

# Build the flake checks and evaluate Den tests.
[group('quality')]
check-build: _flake-check _den-tests

# Run formatting, lint, and no-build Flake checks in sequence.
[group('quality')]
validate: fmt-check lint check

# Validate the selected host by evaluating its system toplevel derivation.
[group('quality')]
[linux]
[macos]
validate-hosts: eval

# Evaluate the selected system toplevel and print its derivation path.
[group('system')]
[linux]
[macos]
eval:
    {{NIX_ALLOW}} nix eval "{{ROOT}}#{{SYSTEM_CONFIGS}}.\"{{HOST}}\".config.system.build.toplevel.drvPath" --impure --show-trace

# The Den package is named after the host. nh needs --impure for local dotfiles.
_system action:
    {{NIX_ALLOW}} nix run {{quote(ROOT + "#" + HOST_PACKAGE)}} -- {{quote(action)}} --impure

# Build the selected system generation.
[group('system')]
[linux]
[macos]
build: (_system "build")

# Build and activate the selected system generation.
[group('system')]
[linux]
[macos]
switch: (_system "switch")

# Make the selected generation the default for the next boot.
[group('system')]
[linux]
boot: (_system "boot")

# Activate the selected configuration temporarily.
[group('system')]
[linux]
test: (_system "test")

# Run the selected host's MicroVM runner. Set NH_VM_HOST to select an independent guest.
[group('system')]
[linux]
vm:
    {{NIX_ALLOW}} nix run --impure "{{ROOT}}#nixosConfigurations.\"{{VM_HOST}}\".config.system.build.microvmRunner"

# Open an interactive NixOS REPL for the selected host.
[group('system')]
[linux]
repl:
    {{NIX_ALLOW}} nixos-rebuild repl --flake "{{ROOT}}#{{HOST}}" --impure

# Open an interactive Nix REPL with the root flake loaded.
[group('system')]
[macos]
repl:
    {{NIX_ALLOW}} nix repl "{{ROOT}}" --impure

# The root flake checks deployment node names across both platforms.
_deployment-targets:
    @{{NIX_ALLOW}} nix eval --json "{{ROOT}}#lib.deploymentTargets" --impure

# List deployment nodes defined by the Flake.
[group('remote')]
deploy-nodes:
    @just --justfile "{{ROOT}}/justfile" _deployment-targets | jq -r 'keys[]'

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

    targets=$(just --justfile "{{ROOT}}/justfile" _deployment-targets)
    interactive=false
    if [[ -z "$node" ]]; then
        interactive=true
        entries=$(jq -r 'keys[]' <<< "$targets")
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
    target_json=$(jq -ce --arg node "$node" '.[$node] // error("Unknown deployment node: " + $node)' <<< "$targets")
    target_class=$(jq -r '.class' <<< "$target_json")
    case "$target_class" in
        nixos|darwin) ;;
        *) printf 'Unsupported deployment class: %s\n' "$target_class" >&2; exit 1 ;;
    esac
    default_ip=$(jq -r '.hostname' <<< "$target_json")
    default_port=$(jq -r '.port' <<< "$target_json")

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
            "{{ROOT}}#$toplevel_attr" \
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
        cd "{{ROOT}}"
        if command -v deploy >/dev/null; then
            {{NIX_ALLOW}} deploy "${deploy_args[@]}" ".#$node.system" -- --impure
        else
            {{NIX_ALLOW}} nix develop "{{ROOT}}#deploy" --command deploy "${deploy_args[@]}" ".#$node.system" -- --impure
        fi
    fi

# Install a registered NixOS configuration; nixos-anywhere reformats the selected disk.
[group('remote')]
[linux]
[macos]
remote_install $configuration $ip $port:
    INSTALL_CONFIGURATION="$configuration" \
    INSTALL_HOST="root@$ip" \
    INSTALL_SSH_PORT="$port" \
    nix run "{{ROOT}}#remote_install" --

# List Den desktop profiles and mark those enabled for the selected NixOS host.
[group('nixos')]
[linux]
desktop:
    @nix eval --json --impure "{{ROOT}}#lib.desktopProfiles" | jq -r --arg host "{{HOST}}" '(.enabled[$host] // error("Unknown NixOS host: " + $host)) as $enabled | .available[] as $name | $name + (if ($enabled | index($name)) != null then "  (current)" else "" end)'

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

# Collect garbage older than seven days from both the user and system profiles.
[group('store')]
gc: gc-user gc-system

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

# Enter the general development shell defined by this Flake.
[group('devShell')]
dev:
    nix develop "{{ROOT}}"

# Enter the dedicated SOPS environment with SOPS and age available.
[group('devShell')]
sops:
    nix develop "{{ROOT}}#sops" --command env DIRENV_DISABLE=1 zsh -i

