{ lib, pkgs, ... }:

{
  # Passwordless default keyring so the Secret Service is unlocked
  # automatically under greetd autologin.
  home.activation.defaultKeyring = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    keyring_dir="$HOME/.local/share/keyrings"
    if [ ! -f "$keyring_dir/Default_keyring.keyring" ]; then
      mkdir -p "$keyring_dir"
      chmod 700 "$keyring_dir"
      cat > "$keyring_dir/Default_keyring.keyring" <<EOF
[keyring]
display-name=Default keyring
ctime=$(date +%s)
mtime=0
lock-on-idle=false
lock-after=false
EOF
      chmod 600 "$keyring_dir/Default_keyring.keyring"
    fi
    if [ ! -f "$keyring_dir/default" ]; then
      printf 'Default_keyring\n' > "$keyring_dir/default"
      chmod 644 "$keyring_dir/default"
    fi
  '';
}
