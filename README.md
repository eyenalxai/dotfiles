# liuchu and aurora NixOS and dotfiles

Private yadm repository rooted at `/home/gec` managing two NixOS hosts:

- `liuchu`: x86_64 workstation on NixOS 26.11.
- `aurora`: Apple Silicon MacBook running Aurora NixOS (NixOS 27.05 with Aurora's locked nixpkgs-unstable).

It tracks one NixOS/Home Manager flake, non-paid agent skills, and yadm's own config/bootstrap. Home Manager owns the user dotfiles and desktop configuration.

## Layout

```text
/home/gec/
  .gitignore                          # allow-list for this yadm worktree
  README.md
  .agents/                            # non-paid agent skills and skill lock metadata
  .config/yadm/config                 # yadm encryption recipient
  .config/yadm/bootstrap              # post-clone checks and next steps
  .local/share/nixos/
    flake.nix  flake.lock
    hosts/
      liuchu/                         # workstation hardware, boot, networking, local apps
      aurora/                         # Aurora machined config, filesystem UUIDs, SSH/update settings
    modules/
      common.nix                      # shared NixOS settings, SSH authorization, known hosts
      desktop.nix                     # shared Hyprland, UWSM, greetd, PipeWire, portals, fonts
      apps.nix                        # shared GUI/VPN/1Password/GnuPG/nix-ld app configuration
      happ-desktop.nix                # local Happ package module
    home/
      common.nix                      # shared user packages, Bash, Git, OpenCode config
      desktop.nix                     # shared Hyprland/Quickshell/Ghostty/fuzzel/mako/lock setup
      apps.nix                        # shared app packages, 1Password autostart, Hex/Procheiro services
      liuchu.nix                      # liuchu entry point importing common, desktop and apps
      aurora.nix                      # aurora entry point importing common, desktop and apps
      hyprland.lua  workspaces.lua  opencode.json  assets/  quickshell/
    pkgs/                             # architecture-aware local packages (Bun, rata, OpenCode, Hex, iyakki, procheiro, Helium, AmneziaVPN, Happ)
```

The flake exposes two independent outputs:

- `liuchu` uses nixpkgs `nixos-26.11`, Home Manager `release-26.11`, `blood-nix`, and the private `iyakki-src` input.
- `aurora` uses the locked `aurora-silicon/nixos-aurora` channel input (Aurora's own kernel, Mesa, firmware, signed cache and patched Hyprland), its locked nixpkgs-unstable, Home Manager `master` following Aurora's nixpkgs, and the `blood-nix` overlay.

Shared modules must evaluate under both pins. Host differences belong in the host modules; shared desktop helper commands use host-neutral names (`desktop-power-menu`, `desktop-screenshot`, `desktop-hyprpolkitagent`, Quickshell config `desktop`), and the lock screen label follows `networking.hostName`. No yadm alternates or templates are used.

Runtime state and secrets stay ignored: `service.json`, Nix access tokens, GitHub CLI auth, VPN and Happ data, GPG private material, keyrings, 1Password and browser profiles, shell history, backups, and generated `result` symlinks.

Both hosts install the same app set: 1Password, OpenCode Desktop (with bundled CLI), Bun, rata, Helium, Hex, Happ, AmneziaVPN, Blood tooling, iyakki, procheiro, Telegram, Nautilus and the desktop utilities. Prebuilt packages select their x86_64 or aarch64 release artifact; Bun, Helium, Hex and Happ have arm64 builds, and Blood supports aarch64-linux. The flake input `iyakki-src` points to the private `eyenalxai/iyakki` repository (tag `v0.1.0`); on liuchu it is fetched with existing GitHub credentials, and on aurora its source is copied into the Nix store from liuchu because the flake's HTTPS fetcher has no GitHub token there yet (aurora's Git-over-SSH access uses the 1Password agent). Both hosts sign in to 1Password manually, enable its SSH agent, and restore the GPG secret key separately; the 1Password package, autostart entry, SSH agent environment, GnuPG agent and Git configuration are shared.

## aurora specifics

- `aurora` keeps `aurora.desktop = "minimal"` and adds the shared Hyprland + UWSM + `greetd` autologin stack from `modules/desktop.nix`. Aurora's overlay patches Hyprland for Apple display formats, and its `gpu-ready` service gates `greetd` until the GPU render node is ready.
- `hosts/aurora/owner.nix` points `aurora.update.flake` at `/home/gec/.local/share/nixos#aurora`, so `sudo aurora-update` updates and switches this consumer flake.
- SSH is declarative: `aurora.openssh.startAtBoot = true` enables `sshd` at boot and opens TCP 22, `modules/common.nix` disables password and keyboard-interactive authentication, and only the 1Password `SSH Personal` public key is authorized for `gec`. The user password hash stays outside the Nix store at `/var/lib/aurora/owner-password.hash`.
- Both hosts can fetch and push the repository over SSH through the 1Password agent and sign commits with the GPG key once its passphrase is entered. The shared app module installs 1Password, AmneziaVPN, Happ, OpenCode Desktop, Bun, rata, Helium, Hex, Blood tooling, iyakki and procheiro on both hosts; 1Password sign-in and SSH agent enablement remain manual on a fresh install.

## Commit identity and signing

Home Manager generates `~/.config/git/config` from `home/common.nix`:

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

The signing key fingerprint is public. The GPG secret key for `62D6F8BFF51C0DA9` and its passphrase are not in this repository. Restore the secret key separately before signing or decrypting; it is present on both hosts, and its passphrase can be cached in the passwordless default keyring after the first prompt. Verify a commit signature with:

```sh
yadm log --show-signature -1
```

## Rebuild commands

Both hosts use the shared flake at `/home/gec/.local/share/nixos`; `/etc/nixos` is a symlink to that directory on both machines.

```sh
# liuchu
nixos-rebuild build --no-link --flake /home/gec/.local/share/nixos#liuchu
sudo nixos-rebuild switch --flake /home/gec/.local/share/nixos#liuchu

# aurora (run on aurora or over SSH)
nixos-rebuild build --no-link --flake /home/gec/.local/share/nixos#aurora
sudo nixos-rebuild switch --flake /home/gec/.local/share/nixos#aurora
sudo aurora-update   # updates and switches the aurora input from channel-testing
```

Use the absolute flake path and keep `result` links outside the flake directory or pass `--no-link`. Nix treats `/home/gec/.local/share/nixos` as a path flake because yadm has no `.git` in `$HOME`, so keep the flake directory free of untracked secrets and scratch files. After an Aurora switch the bootloader stage may arm a one-time Stage 2 trial; the next boot commits it after the device-tree check.

## Fresh-machine rebuild

For `liuchu`:

1. Install NixOS 26.11 x86_64 with the disk layout expected by `hosts/liuchu/hardware-configuration.nix`: LUKS mapping `cryptroot`, Btrfs subvolumes `@`, `@home`, `@nix`, `@var`, `@snapshots`, and a vfat `/boot` ESP. Create user `gec` with `wheel` and set its password separately; password hashes are not stored in this flake.
2. On different hardware or recreated filesystems, regenerate the hardware module (`nixos-generate-config`) and merge it into `hosts/liuchu/hardware-configuration.nix`, keeping the `cryptroot` mapping and subvolume names.
3. Sign in to the 1Password desktop app and unlock it. Enable **Settings → Developer → Use SSH agent**; `SSH Dotfiles` is registered as a write-enabled deploy key on the repository, and the tracked configuration exports `SSH_AUTH_SOCK=/home/gec/.1password/agent.sock` and autostarts 1Password in the graphical session on both hosts.
4. Obtain the repository over SSH on a system that has Git credentials (liuchu):

   ```sh
   nix shell nixpkgs#yadm nixpkgs#git nixpkgs#openssh nixpkgs#gnupg
   yadm clone --no-bootstrap git@github.com:eyenalxai/dotfiles.git
   yadm status -uall
   yadm bootstrap
   ```

   `yadm clone` leaves existing differing files untouched; review `yadm diff` and reconcile only intended paths.
5. Verify the GPG secret key is present (`gpg --list-secret-keys --keyid-format long 62D6F8BFF51C0DA9`); restore it from its separate backup if needed.
6. Make `/etc/nixos` point at the repository (`sudo rm -rf /etc/nixos && sudo ln -sfn /home/gec/.local/share/nixos /etc/nixos`), then validate and switch as above. Reboot when convenient so greetd, UWSM, LUKS, and systemd-boot state are fresh.

For `aurora`, use the Aurora installer and keep the generated `machine.nix` and owner password flow; the tracked files are `hosts/aurora/machine.nix` (Aurora image layout, initial state version, desktop profile) and `hosts/aurora/owner.nix` (hostname, user password file reference, SSH boot settings, update flake path). After install, place the tracked flake at `/home/gec/.local/share/nixos` (clone directly or copy tracked files and yadm history from liuchu over SSH), make `/etc/nixos` a symlink to it, and switch with `#aurora`. Sign in to 1Password and enable the SSH agent for Git access; restore the GPG secret key separately for signing. The private `iyakki-src` source must be present in aurora's Nix store (copied from liuchu) or fetched with GitHub HTTPS credentials.

## Encryption when needed

No file is encrypted today. `.config/yadm/config` sets `yadm.gpg-recipient = 62D6F8BFF51C0DA9`; leave `.config/yadm/encrypt` absent until a file needs protection.

For a future secret in `$HOME`:

1. Keep the plaintext file out of Git. Add its pattern to `~/.config/yadm/encrypt` (patterns are relative to `/home/gec`; yadm 3.5.0 supports globs and `!` exclusions).
2. Allow `.config/yadm/encrypt` and `.local/share/yadm/archive` in `.gitignore` so yadm can stage them. Do not unignore `.local/share/yadm/repo.git` or any runtime directory.
3. Run `yadm encrypt`, then add and commit only the encrypt list and archive. The archive is `~/.local/share/yadm/archive`; plaintext originals remain on disk and are excluded in the repo-local `info/exclude`. yadm 3.5.0 skips files that are already tracked, so never commit plaintext first.
4. On a fresh machine, restore the GPG secret key and passphrase, clone, then run `yadm decrypt`. `yadm decrypt -l` lists archive members without extracting.

If NixOS activation itself ever needs a secret, use sops-nix with a key available to root at activation; do not put plaintext secrets in the flake or Nix store.

## Verification

Common desktop, app and repository checks on either host:

```sh
nixos-version
yadm status
systemctl --user is-active quickshell.service hypridle.service hyprpaper.service hex.service procheiro.service
systemctl --user is-enabled quickshell.service hypridle.service hyprpaper.service hex.service procheiro.service
hyprctl version | head -1
command -v ghostty desktop-power-menu desktop-screenshot desktop-hyprpolkitagent adw-bluetooth
command -v 1password opencode opencode-desktop helium happ AmneziaVPN \
  bun rata blood blood-0.0.19 hex procheiro iyakki
test -L /etc/nixos && readlink /etc/nixos
echo "$SSH_AUTH_SOCK"      # /home/gec/.1password/agent.sock
cat /etc/1password/custom_allowed_browsers    # should contain helium
ls -l "$HOME/.local/share/keyrings/Default_keyring.keyring"
gpg --list-secret-keys --keyid-format long 62D6F8BFF51C0DA9
SSH_AUTH_SOCK="$HOME/.1password/agent.sock" ssh-add -l
SSH_AUTH_SOCK="$HOME/.1password/agent.sock" ssh -T git@github.com   # exits 1 on success
git ls-remote git@github.com:eyenalxai/dotfiles.git HEAD
```

Signing history check:

```sh
yadm log --show-signature -1
```

Aurora SSH checks from liuchu (key login uses the `SSH Personal` key from 1Password; password login must fail):

```sh
ssh -o PreferredAuthentications=publickey -o PasswordAuthentication=no gec@192.168.1.134 'hostname'
ssh -o PreferredAuthentications=password -o PubkeyAuthentication=no -o BatchMode=yes gec@192.168.1.134 true   # must fail
ssh gec@192.168.1.134 'systemctl is-enabled sshd; sudo sshd -T | grep -iE "^(passwordauthentication|kbdinteractiveauthentication)"'
```

1Password still needs manual GUI setup on each fresh machine: sign in and unlock, enable **Settings → Developer → Use SSH agent**, enable **Settings → Browser → Connect with 1Password in the browser**, install the 1Password extension in Helium from the Chrome Web Store, and enable **Integrate this extension with the 1Password desktop app** in the extension settings. `programs._1password-gui.customAllowedBrowsers = [ "helium" ]` writes `/etc/1password/custom_allowed_browsers`; 1Password creates native messaging manifests at runtime. Helium is not an officially tested 1Password browser, so treat that integration as working but best-effort. Restore the GPG secret key separately on each fresh machine; the first signing or decryption prompts for its passphrase.
