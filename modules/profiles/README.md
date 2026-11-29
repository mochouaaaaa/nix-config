# Profiles

Profiles are composition layers. Feature implementations remain under `modules/`; Hosts select roles and combine them explicitly.

## CLI

- `profiles.cli.base`: everyday CLI tools, Git, and Tmux.
- `profiles.cli.development`: CLI base, Direnv, and Neovim.
- `profiles.cli.system`: CLI base, SSH, and system-management tools.
- `profiles.cli.full`: development and system CLI roles.

## Desktop

- `profiles.desktop.base`: core desktop integration, desktop user defaults, and desktop hardware integration.
- `profiles.desktop.apps.*`: opt-in application categories (browsers, communication, office, notes, media, audio, gaming, remote access, email, API clients, databases, and Flatpak).
- `profiles.desktop.full`: desktop base plus the project's full application selection.
- `profiles.desktop.sessions.*`: compositor / desktop-environment sessions only. They do not implicitly include a workstation role.

## Workstation

- `profiles.workstation.base`: CLI base, VS Code, and Kitty.
- `profiles.workstation.development`: workstation base, development CLI, and selected language toolchains.
- `profiles.workstation.system`: workstation base and system CLI.
- `profiles.workstation.remote`: workstation base and remote desktop tools.
- `profiles.workstation.full`: development, system, and remote workstation roles.

## Composition policy

1. Feature modules implement configuration.
2. Public feature aggregates group related functionality.
3. Profiles compose features for a usage scenario.
4. Host definitions select profiles and host-specific features.

The `_.` namespace remains the private feature surface used by role aggregators. It is intentional and is not a public import interface.
