# Profiles

Profiles are composition layers. Feature implementations remain under `modules/`; Hosts select roles and combine them explicitly.

## CLI

- `profiles.cli.base`: Git and a small set of essential command-line tools.
- `profiles.cli.interactive`: CLI base plus Tmux, shell navigation, and interactive tools.
- `profiles.cli.development`: interactive CLI, Direnv, and Neovim.
- `profiles.cli.system`: CLI base, SSH, and system-management tools.
- `profiles.cli.full`: development and system CLI roles.

## Desktop

- `profiles.desktop.base`: core desktop integration, desktop user defaults, and desktop hardware integration.
- `profiles.desktop.development`: workstation development tools and IDE applications for a desktop host.
- `profiles.desktop.apps.*`: opt-in application categories (browsers, communication, office, notes, media, audio, gaming, remote access, email, API clients, databases, and Flatpak).
- `profiles.desktop.apps.selected { enabled = [ ... ]; }`: select application categories by name. An empty list adds no applications.
- `profiles.desktop.full`: desktop base plus the project's full application selection.
- `profiles.desktop.sessions.*`: compositor / desktop-environment sessions only. They do not implicitly include a workstation role.

## Workstation

- `profiles.workstation.base`: CLI base, VS Code, and Kitty.
- `profiles.workstation.development`: workstation base, development CLI, and selected language toolchains; IDE applications are selected by `profiles.desktop.development`.
- `profiles.workstation.system`: workstation base and system CLI.
- `profiles.workstation.remote`: workstation base and remote desktop tools.
- `profiles.workstation.full`: development, system, and remote workstation roles.

## Server

- `profiles.server.base`: core host settings and system CLI tools. It does not select any service.
- `profiles.server.deployment`: server base and OpenSSH for a remote deployment target.
- `profiles.server.monitoring`: Prometheus node exporter; add it only where monitoring is required.
- `profiles.server.database.postgresql`: PostgreSQL service. Other databases can be selected through `workloads`.
- `profiles.server.workloads { services = [ ... ]; databases = [ ... ]; containers = [ ... ]; }`: select named feature aspects from the service, database, and virtualisation namespaces. All three lists default to empty.

Example for a database host:

```nix
includes = with den.aspects; [
  profiles.server.deployment
  profiles.server.monitoring
  (profiles.server.workloads {
    databases = [ "postgresql" ];
    containers = [ "podman" ];
  })
];
```

For a distributed service host, combine `profiles.server.base` with only its required service and container aspects. Keep disks, secrets, network addresses, and hardware in `hosts/<user>@<host>/`.

The current NixOS desktop lists its application and service categories explicitly. `profiles.desktop.full` remains a convenient preset for hosts that want every desktop application category; its expansion may change as categories are added.

## WSL

- `profiles.wsl`: WSL integration, Linux and core settings, full CLI tools, and VS Code. It excludes the Limine boot loader and KVM hardware aspects because WSL manages its own boot process.

## Composition policy

1. Feature modules implement configuration.
2. Public feature aggregates group related functionality.
3. Profiles compose features for a usage scenario.
4. Host definitions select profiles and host-specific features.

The `_.` namespace remains the private feature surface used by role aggregators. It is intentional and is not a public import interface.
