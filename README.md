# Mochou's Nix Configuration

I use this repository to manage my Linux desktop, macOS machine, WSL environment, and remote NixOS hosts. It combines Nix flakes, [flake-parts](https://github.com/hercules-ci/flake-parts), [Den](https://github.com/denful/den), and [Home Manager](https://github.com/nix-community/home-manager).

Each host selects a set of reusable **aspects**. An aspect groups the configuration for one feature, such as a desktop session or a development tool. Shared features live in [modules/](./modules/), while hardware settings and other machine-specific choices live in [hosts/](./hosts/).

> **Before deploying:** These configurations target my own machines. Review the host definition, hardware settings, disk layout, and secret key paths before using them on another system.

## Hosts

Host directories follow the pattern `hosts/<system>/<username>@<hostname>/`. Start with the `aspect.nix` file in each directory to see which features the host uses.

| Host | System | Platform | Purpose |
| --- | --- | --- | --- |
| [mochou@nixos](./hosts/x86_64-linux/mochou@nixos/) | `x86_64-linux` | NixOS | Linux desktop |
| [mochou@remote](./hosts/x86_64-linux/mochou@remote/) | `x86_64-linux` | NixOS | Remote installation and deployment |
| [mochou@wsl](./hosts/x86_64-linux/mochou@wsl/) | `x86_64-linux` | NixOS-WSL | Windows Subsystem for Linux |
| [mochou@microvm-test](./hosts/x86_64-linux/mochou@microvm-test/) | `x86_64-linux` | NixOS | MicroVM test guest |
| [mochou@darwin](./hosts/x86_64-darwin/mochou@darwin/) | `x86_64-darwin` | nix-darwin | macOS |

## Common tasks

Run [just](https://just.systems/) from the repository root to list the recipes available on your platform.

```bash
just hosts          # List configured hosts
just host-config    # Print the selected host's Nix files
just check          # Evaluate flake checks without building derivations
just fmt            # Format Nix files
just lint           # Run statix and deadnix
just eval           # Evaluate the selected system without building it
just build          # Build the system without activating it
just switch         # Build and activate the system
```

By default, `just` selects the host matching your current `username@hostname`. Set `NH_HOST` to select another host on the same platform. For example, on Linux:

```bash
NH_HOST=mochou@nixos just eval
NH_HOST=mochou@nixos just build
```

### Remote installation and deployment

- **[Install or reinstall NixOS](./docs/installation.md)** with nixos-anywhere and Disko. **This repartitions and formats the target disk.** Verify the disk before proceeding.
- **[Update an existing NixOS host](./docs/remote-deployment.md)** using the deployment recipes. Routine deployments do not run Disko.

## Repository layout

```text
.
├── flake.nix          # Shared inputs and flake setup
├── flake.lock         # Pinned input versions
├── flakes/            # Linux and Darwin platform definitions
├── justfile           # Checks, builds, activation, and deployment
├── hosts/             # Host definitions and hardware settings
├── lib/               # Shared Nix helpers
├── modules/           # Den aspects and reusable configuration
├── docs/              # Installation and deployment guides
└── pkgs/              # Custom packages
```

## How the configuration fits together

The [root flake](./flake.nix) defines shared inputs. The [Linux](./flakes/linux/) and [Darwin](./flakes/darwin/) configurations supply platform-specific inputs. `flake-parts` assembles the configuration, and [import-tree](https://github.com/vic/import-tree) discovers modules under `modules/`.

[Den](./modules/den/) separates the choice of features from their implementation. A host can include a desktop profile, for example, without importing each desktop component individually. Aspects keep NixOS, nix-darwin, and Home Manager settings separate so that each platform receives only the configuration it needs.

To explore the desktop configuration, start with the [desktop profiles](./modules/profiles/desktop/), then follow the relevant [session](./modules/desktop/sessions/), [shell](./modules/desktop/shell/), or [launcher](./modules/desktop/launcher/) module.

## Features

Each host enables a subset of the following features.

| Area | Components |
| --- | --- |
| System and user configuration | [NixOS](https://nixos.org/), [nix-darwin](https://github.com/nix-darwin/nix-darwin), [Home Manager](https://github.com/nix-community/home-manager), NixOS-WSL |
| Desktop environments and compositors | [Hyprland](https://hypr.land/), [niri](https://github.com/YaLTeR/niri), [KDE Plasma](https://kde.org/), [COSMIC](https://system76.com/cosmic), [Umbriel](https://docs.noctalia.dev/umbriel/) |
| Desktop shell and launcher | [Noctalia](https://github.com/noctalia-dev/noctalia), [Vicinae](https://github.com/vicinaehq/vicinae) |
| Terminal and input | [kitty](https://github.com/kovidgoyal/kitty), Rime |
| Development | Go, Node.js, Python, Rust, [Visual Studio Code](https://code.visualstudio.com/), Neovim |
| Applications | Browsers, API and database clients, audio and media tools, messaging, email, notes, remote access, and office software |
| AI coding tools | Codex, Antigravity, and MCP servers |
| Secrets | [sops-nix](https://github.com/Mic92/sops-nix) with [shared settings and per-aspect secret declarations](./modules/security/sops/) |
| Persistence | [preservation](https://github.com/nix-community/preservation) |

## Further reading

- [Nix flakes](https://nix.dev/concepts/flakes.html)
- [flake-parts](https://github.com/hercules-ci/flake-parts)
- [Den](https://github.com/denful/den)
- [import-tree](https://github.com/vic/import-tree)
- [Home Manager](https://github.com/nix-community/home-manager)
- [nix-darwin](https://github.com/nix-darwin/nix-darwin)
