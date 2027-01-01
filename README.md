# Mochou's Nix Configuration

I use this repository to manage my NixOS, nix-darwin, and Home Manager
configurations with Den. If you maintain your own Den configuration, the CLI
profile is a small example of how to select a set of tools in one place and
include that selection from a host.

The host configurations show how these pieces fit together on my machines. Start
with the CLI example below to adapt one part of the setup to your own
configuration.

| System                      | Where to start                                                                                                                                                                 |
| --------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Linux desktop and macOS     | The [workstation profile](./modules/profiles/workstation.nix) is selected by both desktop hosts. See the [components](#components) for individual tools.                       |
| Windows Subsystem for Linux | The [WSL profile](./modules/profiles/wsl.nix) combines shared development tools with Windows integration.                                                                      |
| Remote NixOS and MicroVM    | The [server profile](./modules/profiles/server.nix) groups services. The [MicroVM host](./hosts/x86_64-linux/mochou@microvm-test/) shows a guest you can run locally on Linux. |

## Check how the CLI profile enables jq

From the root of this checkout, evaluate the Home Manager option for jq. Here,
`mochou@remote` names a NixOS configuration declared in the local flake. A
result of `true` means this checkout enables jq for `mochou` in that
configuration.

```bash
nix eval --json '.#nixosConfigurations."mochou@remote".config.home-manager.users.mochou.programs.jq.enable'
# true
```

| Follow the setting                                                | What the module does                                                       |
| ----------------------------------------------------------------- | -------------------------------------------------------------------------- |
| [Host declaration](./hosts/x86_64-linux/mochou@remote/aspect.nix) | Selects `profiles.server.base`.                                            |
| [Server profile](./modules/profiles/server.nix)                   | Includes `profiles.cli.system`.                                            |
| [CLI profiles](./modules/profiles/cli.nix)                        | `system` includes `base`, which selects `core`, `fd`, `jq`, and `ripgrep`. |
| [jq aspect](./modules/programs/cli/jq.nix)                        | Sets `programs.jq.enable = true` in Home Manager.                          |

To use jq in your own Den project with Home Manager enabled, copy
[jq.nix](./modules/programs/cli/jq.nix) into the modules your flake loads. Add
its name to the `includes` list of an aspect your host already selects:

```nix
includes = [ den.aspects.programs.cli.jq ];
```

The names under `profiles.cli` and `programs.cli` are defined in this
repository. If you adapt the whole base profile, review its four includes. In
particular, [core.nix](./modules/programs/cli/core.nix) defines a personal shell
alias that blocks `rm` and suggests `trash-put`.

## More examples to adapt

- [Collect Flatpak apps across aspects](./modules/desktop/flatpak.nix). Follow
  `flatpak-apps` into the Home Manager package list and per-app overrides.
- [Route platform-specific Home Manager settings](./modules/den/policies/hm-platforms.nix).
  The policy selects `hmLinux` or `hmDarwin` from the host class and routes its
  definitions into `homeManager`.

## Components

The [Linux desktop host](./hosts/x86_64-linux/mochou@nixos/aspect.nix) selects
Umbriel, Noctalia, and Vicinae together. The table links to the modules that
implement those choices and the alternatives available to other hosts.

| Area                      | Configuration                                                                                                                                                                                                       |
| ------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Desktop session           | [Umbriel](./modules/desktop/sessions/umbriel/), [niri](./modules/desktop/sessions/niri/), [Hyprland](./modules/desktop/sessions/hyprland/), [KDE Plasma](./modules/desktop/sessions/kde/)                           |
| Shell and launcher        | [Noctalia](./modules/desktop/shell/noctalia/) and [Vicinae](./modules/desktop/launcher/vicinae/)                                                                                                                    |
| Terminal and file manager | [kitty](./modules/programs/terminals/kitty/), [tmux](./modules/programs/terminals/tmux.nix), [Yazi](./modules/programs/cli/yazi.nix)                                                                                |
| Input                     | Rime on [Linux](./modules/programs/input-methods/rime/linux.nix) and [macOS](./modules/programs/input-methods/rime/darwin.nix)                                                                                      |
| Applications              | [Browsers](./modules/programs/browsers/), [desktop applications](./modules/programs/desktop/), and [Flatpak integration](./modules/desktop/flatpak.nix)                                                             |
| Development               | [Neovim](./modules/development/editors/neovim/), [VS Code](./modules/development/editors/vscode/), [language toolchains](./modules/development/languages/), and [coding assistants](./modules/development/codeing/) |
| Host data                 | [SOPS workflow](./modules/security/sops/README.md) and [persistent paths](./modules/preservation/)                                                                                                                  |

## My hosts

> **Before deploying:** These configurations target my own machines. Review the
> host definition, hardware settings, disk layout, and secret key paths before
> using them on another system.

Host directories follow the pattern `hosts/<system>/<username>@<hostname>/`.
Start with the `aspect.nix` file in each directory to see which features the
host uses.

| Host                                                             | System          | Platform   | Purpose                            |
| ---------------------------------------------------------------- | --------------- | ---------- | ---------------------------------- |
| [mochou@nixos](./hosts/x86_64-linux/mochou@nixos/)               | `x86_64-linux`  | NixOS      | Linux desktop                      |
| [mochou@remote](./hosts/x86_64-linux/mochou@remote/)             | `x86_64-linux`  | NixOS      | Remote installation and deployment |
| [mochou@wsl](./hosts/x86_64-linux/mochou@wsl/)                   | `x86_64-linux`  | NixOS-WSL  | Windows Subsystem for Linux        |
| [mochou@microvm-test](./hosts/x86_64-linux/mochou@microvm-test/) | `x86_64-linux`  | NixOS      | MicroVM test guest                 |
| [mochou@darwin](./hosts/x86_64-darwin/mochou@darwin/)            | `x86_64-darwin` | nix-darwin | macOS                              |

## Common tasks

Run `just` from the repository root to list the recipes for your platform. The
[justfile](./justfile) groups them by task.

### Check a change

| Command            | What it checks                                                                        |
| ------------------ | ------------------------------------------------------------------------------------- |
| `just tests`       | Runs the aspect tests for every configured system.                                    |
| `just check`       | Evaluates flake checks across all systems with `--no-build`, then runs the Den tests. |
| `just check-build` | Builds the flake checks across all systems, then runs the Den tests.                  |
| `just validate`    | Runs `just fmt-check`, `just lint`, and `just check` in order.                        |

Use `just fmt` to format Nix files in place. Use `just dev` to enter the project
development shell.

### Evaluate or build a host

`just hosts` lists the configured host IDs. Host recipes default to the current
`username@hostname`. Set `NH_HOST` to select another configuration on the same
platform. For example, on Linux:

```bash
NH_HOST=mochou@nixos just host-config  # Inspect the host's Nix files
NH_HOST=mochou@nixos just eval         # Print the system toplevel derivation path
NH_HOST=mochou@nixos just build        # Build the generation without activating it
```

On macOS, evaluate or build the registered nix-darwin host with the same
recipes:

```bash
NH_HOST=mochou@darwin just eval
NH_HOST=mochou@darwin just build
```

Use `just switch` to activate the selected configuration. On Linux, `just boot`
makes it the next boot default and `just test` activates it temporarily. These
recipes pass the hostname part of `NH_HOST` to Den's host package (for example,
`mochou@nixos` selects `.#nixos`) and pass `--impure` to the build or activation
command.

On Linux, run the example guest with `just vm mochou@microvm-test`. With no
guest argument, `just vm` uses `NH_VM_HOST` if set, then falls back to the
selected host.

### Manage flake inputs

| Task                                                              | Command                                                 |
| ----------------------------------------------------------------- | ------------------------------------------------------- |
| Regenerate the root flake after editing module input declarations | `just write-flake`, then `just lock` to lock new inputs |
| Update selected inputs                                            | `just update-input den umbriel`                         |
| Update nixpkgs, Home Manager, and Den together                    | `just update-common`                                    |
| Update every input                                                | `just update`                                           |

### Remote installation and deployment

- **Update an existing host.** Run `just deploy-nodes` to list registered nodes.
  Use `just deploy remote '' '' dry` to dry-activate the node named `remote`
  with its configured address and port. Use `just deploy remote` to switch it.
  [Deployment guide](./docs/remote-deployment.md)
- **Install or reinstall NixOS.**
  `just remote_install <configuration> <ip> <port>` connects as root and runs
  the installer. **This repartitions and formats the target disk.**
  [Installation guide](./docs/installation.md)

## Repository layout

```text
.
├── flake.nix          # Generated flake entry point
├── flake.lock         # Pinned input versions
├── justfile           # Checks, builds, activation, and deployment
├── hosts/             # Host definitions and hardware settings
├── lib/               # Shared Nix helpers
├── modules/           # Den aspects, policies, and feature-specific inputs
│   └── flake/         # Shared input declarations and flake outputs
├── docs/              # Installation and deployment guides
└── pkgs/              # Custom packages
```

## How the configuration fits together

Nix reads the generated [root flake](./flake.nix). Edit shared inputs in
[entry.nix](./modules/flake/entry.nix) and feature-specific inputs beside the
aspect that uses them (for example,
[nix-flatpak](./modules/desktop/flatpak.nix)). See
[Manage flake inputs](#manage-flake-inputs) for the regeneration commands.
[import-tree](https://github.com/vic/import-tree) loads modules under
`modules/`.

[Den](./modules/den/) separates the choice of features from their
implementation. A host can include a desktop profile, for example, without
importing each desktop component individually. Aspects keep NixOS, nix-darwin,
and Home Manager settings separate so that each platform receives only the
configuration it needs.

To explore the desktop configuration, start with the
[desktop profiles](./modules/profiles/desktop/), then follow the relevant
[session](./modules/desktop/sessions/), [shell](./modules/desktop/shell/), or
[launcher](./modules/desktop/launcher/) module.

## Screenshots

![image](./asset/screenshot_20270101_160342-region.png)
![image](./asset/270101-162058.avif)
![image](./asset/screenshot_20270101_160651-region.png)

## Further reading

- [flake-parts](https://github.com/hercules-ci/flake-parts)
- [Den](https://github.com/denful/den)
- [import-tree](https://github.com/vic/import-tree)
- [Home Manager](https://github.com/nix-community/home-manager)
- [nix-darwin](https://github.com/nix-darwin/nix-darwin)
