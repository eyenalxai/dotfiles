# liuchu NixOS and dotfiles

Public yadm repository rooted at `/home/gec` for the `liuchu` NixOS host. It tracks the complete NixOS/home-manager flake, non-paid agent skills, and the safe loose dotfiles needed to rebuild the machine.

## Layout

```text
/home/gec/
  .gitignore                          # allow-list for this yadm worktree
  README.md
  .agents/                            # non-paid agent skills and skill lock metadata
  .config/git/config                  # Git identity and GPG commit signing
  .config/yadm/config                 # yadm encryption recipient
  .config/yadm/bootstrap              # post-clone checks and next steps
  .config/opencode/opencode.json      # OpenCode provider config (no secret values)
  .local/share/nixos/
    flake.nix  flake.lock
    configuration.nix  home.nix  happ-desktop.nix
    hardware-configuration.nix
    hyprland.lua  workspaces.lua
    assets/  quickshell/  pkgs/
    pkgs/hex/                         # prebuilt Hex 3.9.1 wrapper and systemd service
    pkgs/iyakki/                      # iyakki built from Blood source
    pkgs/procheiro/                   # procheiro built from Blood source
    pkgs/bun/                         # prebuilt Bun 1.5.0
    pkgs/rata/                        # rata 0.14.1 built with Bun 1.5.0
    pkgs/opencode/                    # OpenCode CLI 2.6.7 built from source
    pkgs/opencode-desktop/            # OpenCode Desktop 2.6.7 with bundled CLI
```

`bun` uses the official Bun 1.5.0 prebuilt Linux binary. `rata` and `opencode` are TypeScript built from source with Bun; `opencode-desktop` is the native Rust/Rune desktop app with the bundled OpenCode CLI sidecar.

Runtime state and secrets stay ignored: `service.json`, Nix access tokens, GitHub CLI auth, VPN and Happ data, GPG private material, keyrings, 1Password and browser profiles, shell history, backups, and the generated `result` symlink.

The flake input `iyakki-src` points to the private `eyenalxai/iyakki` repository (tag `v0.1.0`). Building on a fresh machine requires GitHub credentials for that input, such as a `github.com=...` entry in `access-tokens` in the user and root Nix configuration (mode 0600, never tracked here), or a prefetched source path. `iyakki` and `procheiro` are built from source with Blood `0.0.19`, which the flake keeps installed alongside Blood `0.0.23` (`blood` is 0.0.23; `blood-0.0.19` and `blood-dev-0.0.19` are 0.0.19).

## Commit identity and signing

`~/.config/git/config` is tracked in plaintext:

```ini
[user]
  name = Sax Dhiut
  email = mail@iyxeyl.me
  signingkey = 73A009C53307698E2D92F8FD62D6F8BFF51C0DA9
[commit]
  gpgsign = true
[init]
  defaultBranch = main
```

The signing key fingerprint is public. The GPG secret key for `62D6F8BFF51C0DA9` and its passphrase are not in this repository. Restore the secret key separately on a fresh machine before signing or decrypting. When pinentry asks for the passphrase, saving it in the password manager lets later signs use the passwordless default keyring.

Verify a commit signature with:

```sh
yadm log --show-signature -1
```

## Fresh-machine rebuild

1. Install NixOS 26.11 x86_64 with the disk layout expected by `hardware-configuration.nix`: LUKS mapping `cryptroot`, Btrfs subvolumes `@`, `@home`, `@nix`, `@var`, `@snapshots`, and a vfat `/boot` ESP. Create user `gec` with `wheel` and set its password separately; password hashes are not stored in this flake.
2. On different hardware or recreated filesystems, regenerate `hardware-configuration.nix` (LUKS and ESP UUIDs change when those are recreated). Keep the `cryptroot` mapping and subvolume names. `nixos-generate-config` can produce the hardware module; merge it into `/home/gec/.local/share/nixos/hardware-configuration.nix`.
3. Sign in to the 1Password desktop app and unlock it. Under developer settings confirm the SSH agent is enabled; the default agent exposes the active SSH keys from Personal/Private/Employee vaults. `SSH Dotfiles` is registered as a write-enabled deploy key on the repository. The tracked NixOS configuration exports `SSH_AUTH_SOCK=/home/gec/.1password/agent.sock` and autostarts 1Password in the graphical session.
4. Obtain the repository over SSH. On a fresh system without yadm or git, use a temporary shell:

   ```sh
   nix shell nixpkgs#yadm nixpkgs#git nixpkgs#openssh nixpkgs#gnupg
   # inside that temporary shell:
   yadm clone --no-bootstrap git@github.com:eyenalxai/dotfiles.git
   yadm status -uall
   yadm bootstrap
   ```

   `yadm clone` leaves existing differing files untouched and prints a note. Review `yadm diff` and reconcile only the paths you intend to replace. Prefer `--no-bootstrap` on first clone, inspect the checked-out script, then run `yadm bootstrap` (or use `yadm clone --bootstrap` for a trusted clone).
5. Verify the GPG secret key is present (`gpg --list-secret-keys --keyid-format long 62D6F8BFF51C0DA9`); restore it from its separate backup if needed.
6. Validate and switch:

   ```sh
   nixos-rebuild build --no-link --flake /home/gec/.local/share/nixos#liuchu
   sudo nixos-rebuild switch --flake /home/gec/.local/share/nixos#liuchu
   ```

   Use the absolute flake path. `result` is intentionally not tracked; keep build links outside the flake directory or pass `--no-link`. Nix treats `/home/gec/.local/share/nixos` as a path flake because yadm has no `.git` in `$HOME`, so keep the flake directory free of untracked secrets and scratch files.
7. Reboot when convenient so greetd, UWSM, LUKS, and systemd-boot state are fresh.

## Encryption when needed

No file is encrypted today. `.config/yadm/config` sets `yadm.gpg-recipient = 62D6F8BFF51C0DA9`; leave `.config/yadm/encrypt` absent until a file needs protection.

For a future secret in `$HOME`:

1. Keep the plaintext file out of Git. Add its pattern to `~/.config/yadm/encrypt` (patterns are relative to `/home/gec`; yadm 3.5.0 supports globs and `!` exclusions).
2. Allow `.config/yadm/encrypt` and `.local/share/yadm/archive` in `.gitignore` so yadm can stage them. Do not unignore `.local/share/yadm/repo.git` or any runtime directory.
3. Run `yadm encrypt`, then add and commit only the encrypt list and archive. The archive is `~/.local/share/yadm/archive`; plaintext originals remain on disk and are excluded in the repo-local `info/exclude`. yadm 3.5.0 skips files that are already tracked, so never commit plaintext first.
4. On a fresh machine, restore the GPG secret key and passphrase, clone, then run `yadm decrypt`. `yadm decrypt -l` lists archive members without extracting.

If NixOS activation itself ever needs a secret, use sops-nix with a key available to root at activation; do not put plaintext secrets in the flake or Nix store.

## Post-clone verification

```sh
# System and services
nixos-version
systemctl --user is-active quickshell.service hypridle.service hyprpaper.service gpg-agent.service hex.service procheiro.service

# Tools and environment
git --version
yadm status
blood --version            # 0.0.23
blood-0.0.19 --version    # 0.0.19
hex --version             # 3.9.1
procheiro --version       # 0.2.0
procheiro doctor
bun --version             # 1.5.0
rata --version            # 0.14.1
gh --version              # authenticate separately; no token is tracked
echo "$SSH_AUTH_SOCK"
SSH_AUTH_SOCK="$HOME/.1password/agent.sock" ssh-add -l
SSH_AUTH_SOCK="$HOME/.1password/agent.sock" ssh -T git@github.com   # exits 1 on success

# Repository auth (read-only; git is on PATH after the switch)
git ls-remote git@github.com:eyenalxai/dotfiles.git HEAD

# Signed history
yadm log --show-signature -1

# 1Password browser allowance and Helium integration
cat /etc/1password/custom_allowed_browsers    # should contain helium
test -f "$HOME/.config/google-chrome/NativeMessagingHosts/com.1password.1password.json" && echo manifest-present
pgrep -af 1Password-BrowserSupport

# Keyring and GPG
ls -l "$HOME/.local/share/keyrings/Default_keyring.keyring"
gpg --list-secret-keys --keyid-format long 62D6F8BFF51C0DA9
```

1Password still needs manual GUI setup on a fresh machine: sign in and unlock, enable **Settings → Browser → Connect with 1Password in the browser**, install the 1Password extension in Helium from the Chrome Web Store, and enable **Integrate this extension with the 1Password desktop app** in the extension settings. `programs._1password-gui.customAllowedBrowsers = [ "helium" ]` writes `/etc/1password/custom_allowed_browsers`; 1Password creates native messaging manifests at runtime (Helium falls back to the Chrome manifest path). Helium is not an officially tested 1Password browser, so treat that integration as working but best-effort.
