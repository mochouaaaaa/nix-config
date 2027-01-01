# SOPS

This directory contains the shared [sops-nix](https://github.com/Mic92/sops-nix) configuration and the encrypted secrets file used by NixOS, nix-darwin, and Home Manager.

## Enter the SOPS shell

Run this from the repository root:

```bash
just sops
```

The recipe in the root `justfile` starts the `.#sops` development shell and opens an interactive Zsh. The shell provides `sops`, `age`, and `zsh`. Run the commands below inside that shell; leave it with `exit`.

## Age identity

The shared SOPS configuration uses:

- Encrypted file: `modules/security/sops/secrets.yaml`
- Age identity: `${config.xdg.configHome}/sops/age/keys.txt`
- Automatic key generation: disabled (`age.generateKey = false`)

The system-level module resolves the key path from the primary user's Home Manager `xdg.configHome`; the Home Manager module uses its own `config.xdg.configHome`. On a typical Linux setup this is `~/.config/sops/age/keys.txt`, but use the actual `xdg.configHome` value configured for the host.

### Provision an existing identity

A new host must receive the **private Age identity matching a recipient already recorded in** `secrets.yaml`. Transfer it through a trusted channel; do not commit it, put it in the Nix store, or paste it into chat.

Create the directory and install the existing private key:

```bash
key_file="${XDG_CONFIG_HOME:-$HOME/.config}/sops/age/keys.txt"
install -d -m 0700 "$(dirname "$key_file")"
install -m 0600 /secure/path/keys.txt "$key_file"
```

The source path above is a placeholder for the securely transferred identity file. The file may contain one or more Age identities, one per line.

Verify that the configured identity can decrypt the repository file without printing plaintext to the terminal:

```bash
sops -d modules/security/sops/secrets.yaml >/dev/null
```

If decryption fails, check the key file path and confirm that the private identity corresponds to one of the file's Age recipients. Generating an unrelated key does not grant access to existing secrets.

### Create an additional identity

To authorize another machine or maintainer, generate a separate identity on that machine:

```bash
new_key="$HOME/new-machine-age-identity.txt"
age-keygen -o "$new_key"
chmod 0600 "$new_key"
age-keygen -y "$new_key"

key_file="${XDG_CONFIG_HOME:-$HOME/.config}/sops/age/keys.txt"
install -d -m 0700 "$(dirname "$key_file")"
if [ -e "$key_file" ]; then
  cat "$new_key" >> "$key_file"
else
  install -m 0600 "$new_key" "$key_file"
fi
chmod 0600 "$key_file"
```

Share only the resulting **public recipient** with the repository maintainer. Add it to the encrypted file from the repository root:

```bash
recipient="age1..." # Replace with the public recipient printed by age-keygen.
sops -r -i --add-age "$recipient" modules/security/sops/secrets.yaml
```

Keep the old recipient until the new identity has been provisioned and tested. To revoke a recipient later, first ensure another authorized identity works, then remove the old recipient:

```bash
old_recipient="age1..." # Replace with the recipient to revoke.
sops -r -i --rm-age "$old_recipient" modules/security/sops/secrets.yaml
```

This repository currently has no `.sops.yaml` creation-rules file, so use the explicit `--add-age` / `--rm-age` flags for recipient changes rather than relying on `sops updatekeys`.

## Edit encrypted secrets

Open the encrypted YAML file with SOPS:

```bash
sops modules/security/sops/secrets.yaml
```

SOPS decrypts the file for the editor and encrypts it again when the editor exits. Add values under the appropriate YAML key, save, and close the editor. Do not replace the file with plaintext YAML or commit decrypted output.

The file currently groups Home Manager credentials under `home:` and contains top-level entries for system services. Examples of keys referenced by modules include:

- `home.github_token`
- `home.caldav_icloud`
- `home.fittencode`
- `home.codestral`
- `home.gemini`
- `next_dns_server`
- `subscription`

The YAML path is the value assigned to a secret's `key` option. For example, `home/github_token` refers to `home.github_token`.

## Declare a secret in a Den aspect

The shared configuration in `config.nix` imports the appropriate sops-nix module for each target class, sets `defaultSopsFile` to this directory's `secrets.yaml`, and points Age at the primary user's Home Manager config directory.

Use the Den attribute matching the module system that consumes the secret:

| Den attribute | Target |
| --- | --- |
| `sopsNixos.module` | NixOS |
| `sopsDarwin.module` | nix-darwin |
| `sopsHome.module` | Home Manager on either platform |
| `sopsHmLinux.module` | Linux-only Home Manager |

Example for a Home Manager secret:

```nix
sopsHome.module = { config, ... }: {
  sops.secrets.my_service_token.key = "home/my_service_token";

  # Use the decrypted file path in the consuming option.
  programs.example.settings.tokenFile = config.sops.secrets.my_service_token.path;
};
```

Example for a NixOS secret:

```nix
sopsNixos.module = { config, ... }: {
  sops.secrets.my_service_token.key = "my_service_token";
  services.example.environmentFile = config.sops.secrets.my_service_token.path;
};
```

These attributes hold deferred modules. The collector in `collect.nix` imports them into the corresponding NixOS, nix-darwin, or Home Manager module system. Keep configuration that references `config.sops.*` inside the deferred module so it is evaluated by the target module system.

Use `config.sops.secrets.<name>.path` when a program expects a file. For generated configuration that embeds secret values, prefer sops-nix templates/placeholders instead of reading secret contents during Nix evaluation; secret values must not enter the Nix store.

## Persistence and security

- `persistHome.directories` preserves `.config/sops/age` with mode `0700`, so the private identity survives home persistence setups.
- Keep `keys.txt` private (`0600`) and its parent directory private (`0700`).
- Never commit Age identities, decrypted secrets, editor backups, or temporary plaintext files.
- The Age recipient is public; the matching identity is private. A public recipient alone cannot decrypt the file.
- Removing a recipient only affects the current encrypted file. It does not erase old Git revisions or invalidate the underlying credentials. If a private key or secret is compromised, rotate the affected credentials as well.

## References

- [sops-nix](https://github.com/Mic92/sops-nix)
- [SOPS Age identity documentation](https://getsops.io/docs/usage/identities/age/)
