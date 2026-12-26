{ config, lib, pkgs, ... }:

let
  opencode = pkgs.callPackage ./pkgs/opencode { };
  opencode-desktop = pkgs.callPackage ./pkgs/opencode-desktop { inherit opencode; };
in

{
  imports = [
    ./hardware-configuration.nix
    ./happ-desktop.nix
  ];

  # Boot: preserve the existing NixOS systemd-boot setup and Windows 11 entry.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.systemd-boot.configurationLimit = 10;
  boot.loader.systemd-boot.editor = false;
  boot.loader.systemd-boot.bootCounting.enable = true;
  boot.loader.systemd-boot.windows = {
    "11" = {
      title = "Windows 11";
      efiDeviceHandle = "HD0b";
    };
  };
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # Hardware support.
  hardware.enableRedistributableFirmware = true;
  hardware.graphics.enable = true;
  hardware.cpu.amd.updateMicrocode = true;

  # Networking: systemd-networkd + systemd-resolved + iwd, no Wi-Fi GUI.
  networking.hostName = "liuchu";
  networking.useNetworkd = true;
  networking.useDHCP = false;
  services.resolved.enable = true;
  systemd.network.wait-online.anyInterface = true;

  systemd.network.networks."10-enp4s0" = {
    matchConfig.Name = "enp4s0";
    networkConfig.DHCP = "ipv4";
    dhcpV4Config.RouteMetric = 100;
    ipv6AcceptRAConfig.RouteMetric = 100;
  };

  systemd.network.networks."20-wlan0" = {
    matchConfig.Type = "wlan";
    networkConfig.DHCP = "ipv4";
    dhcpV4Config.RouteMetric = 600;
    ipv6AcceptRAConfig.RouteMetric = 600;
  };

  networking.wireless.iwd.enable = true;

  # Bluetooth and its user-session helper.
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;
  services.adw-bluetooth.enable = true;

  # The user daemon can start before bluetoothd is ready during activation.
  systemd.user.services.adw-bluetooth-daemon = {
    unitConfig.StartLimitIntervalSec = 0;
    serviceConfig = {
      Restart = "on-failure";
      RestartSec = "2s";
    };
  };

  # Audio.
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
    wireplumber.enable = true;
  };
  security.rtkit.enable = true;

  # Time, locale, and filesystem options carried over from the existing system.
  time.timeZone = "Europe/Samara";
  i18n.defaultLocale = "en_US.UTF-8";

  fileSystems."/".options = [ "compress=zstd" "noatime" ];
  fileSystems."/home".options = [ "compress=zstd" "noatime" ];
  fileSystems."/nix".options = [ "compress=zstd" "noatime" ];
  fileSystems."/var".options = [ "compress=zstd" "noatime" ];
  fileSystems."/.snapshots".options = [ "compress=zstd" "noatime" ];

  # User: password remains managed by the existing shadow database.
  users.groups.bluetooth = { };
  users.users.gec = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "video"
      "render"
      "audio"
      "input"
      "bluetooth"
    ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDh4IcXmNLPEMix5MKco6I1lrMDNxlxk2rwx+fom+fpE SSH Personal"
    ];
  };

  # SSH: key-only access retained.
  services.openssh.enable = true;
  services.openssh.settings.PasswordAuthentication = false;
  services.openssh.settings.KbdInteractiveAuthentication = false;

  # Pin GitHub host keys for SSH clone and push verification.
  programs.ssh.knownHosts = {
    "github.com/ed25519" = {
      hostNames = [ "github.com" ];
      publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl";
    };
    "github.com/ecdsa" = {
      hostNames = [ "github.com" ];
      publicKey = "ecdsa-sha2-nistp256 AAAAE2VjZHNhLXNoYTItbmlzdHAyNTYAAAAIbmlzdHAyNTYAAABBBEmKSENjQEezOmxkZMy7opKgwFB9nkt5YRrYMjNuG5N87uRgg6CLrbo5wAdT/y6v0mKV0U2w0WZ2YB/++Tpockg=";
    };
    "github.com/rsa" = {
      hostNames = [ "github.com" ];
      publicKey = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQCj7ndNxQowgcQnjshcLrqPEiiphnt+VTTvDP6mHBL9j1aNUkY4Ue1gvwnGLVlOhGeYrnZaMgRK6+PKCUXaDbC7qtbW8gIkhL7aGCsOr/C56SJMy/BCZfxd1nWzAOxSDPgVsmerOBYfNqltV9/hWCqBywINIR+5dIg6JTJ72pcEpEjcYgXkE2YEFXV1JHnsKgbLWNlhScqb2UmyRkQyytRLtL+38TGxkxCflmO+5Z8CSSNY7GidjMIZ7Q4zMjA2n1nGrlTDkzwDCsw+wqFPGQA179cnfGWOWRVruj16z6XyvxvjJwbz0wQZ75XK5tKSb7FNyeIEs4TT4jk+S4dhPeAUC5y+bDYirYgM4GC7uEnztnZyaVWQ7B381AK4Qdrwt51ZqExKbQpTUNn+EjqoTwvqNj4kqx5QUCI0ThS/YkOxJCXmPUWZbhjpCg56i+2aB6CmK2JGhn57K5mj0MNdBXA4/WnwH6XoPWJzK5Nyu2zB3nAZp+S5hpQs+p1vN1/wsjk=";
    };
  };

  # Nix and maintenance.
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nix.gc.automatic = true;
  nix.gc.dates = "weekly";
  nix.gc.options = "--delete-older-than 30d";
  system.stateVersion = "26.11";

  zramSwap.enable = true;
  services.btrfs.autoScrub.enable = true;

  # Graphical session: Hyprland with UWSM, Lua config, no XWayland.
  programs.hyprland = {
    enable = true;
    withUWSM = true;
    xwayland.enable = false;
  };

  # greetd autologin into UWSM-managed Hyprland; agreety text login after logout.
  services.greetd = {
    enable = true;
    useTextGreeter = true;
    settings = {
      initial_session = {
        command = "${pkgs.uwsm}/bin/uwsm start -e -D Hyprland hyprland.desktop";
        user = "gec";
      };
      default_session = {
        command = "${pkgs.greetd}/bin/agreety --cmd ${pkgs.bash}/bin/bash";
        user = "greeter";
      };
    };
  };

  # Lock screen PAM service (hyprlock runs in the user session via home-manager).
  security.pam.services.hyprlock = { };

  # Desktop integration.
  security.polkit.enable = true;
  security.polkit.enablePkexecWrapper = true;
  programs.dconf.enable = true;
  gtk.iconCache.enable = true;

  # Runtime-downloaded CEF browser and Office preview engines used by
  # OpenCode Desktop need the FHS loader from nix-ld.
  programs.nix-ld = {
    enable = true;
    libraries = opencode-desktop.passthru.nixLdLibraries;
  };

  xdg.portal = {
    enable = true;
    # programs.hyprland supplies xdg-desktop-portal-hyprland and the GTK portal.
    config = {
      common.default = [
        "hyprland"
        "gtk"
      ];
      # Hyprland reads hyprland-portals.conf first; route the Secret portal to
      # gnome-keyring so org.freedesktop.portal.Secret is available.
      hyprland = {
        default = [
          "hyprland"
          "gtk"
        ];
        "org.freedesktop.impl.portal.Secret" = [ "gnome-keyring" ];
      };
    };
  };

  # System keyring: GNOME Keyring Secret Service (no KDE/Plasma components).
  # greetd autologin has no PAM password to unlock a password-protected
  # keyring; the default keyring is created passwordless (protected by LUKS at
  # rest and file permissions), matching the passwordless autologin layout.
  services.gnome.gnome-keyring.enable = true;
  services.gnome.gcr-ssh-agent.enable = false;

  xdg.terminal-exec = {
    enable = true;
    settings.default = [ "com.mitchellh.ghostty.desktop" ];
  };

  # Fonts and dark theme defaults.
  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    inter
    noto-fonts
    noto-fonts-color-emoji
    noto-fonts-cjk-sans
  ];
  fonts.fontconfig.defaultFonts = {
    sansSerif = [
      "Inter"
      "Noto Sans"
    ];
    monospace = [
      "JetBrainsMono Nerd Font"
      "JetBrains Mono"
      "Noto Sans Mono"
    ];
    emoji = [ "Noto Color Emoji" ];
  };

  environment.sessionVariables = {
    GTK_THEME = "Adwaita-dark";
    XCURSOR_THEME = "Adwaita";
    XCURSOR_SIZE = "24";
    NIXOS_OZONE_WL = "1";
    MOZ_ENABLE_WAYLAND = "1";
    SSH_AUTH_SOCK = "/home/gec/.1password/agent.sock";
  };

  # Unfree allowlist: only the named proprietary packages.
  nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [
    "1password"
    "happ-desktop"
  ];

  # Desktop applications.
  programs.gnupg.agent = {
    enable = true;
    # pinentry-gnome3 is built with libsecret: passphrases can be saved to the
    # unlocked default keyring (pinentry external-cache protocol).
    pinentryPackage = pkgs.pinentry-gnome3;
  };
  programs.amnezia-vpn = {
    enable = true;
    # Local copy of the nixpkgs recipe with the AGW public keys stripped of
    # their trailing newline; the nixpkgs build times out on API requests (1103).
    package = pkgs.callPackage ./pkgs/amnezia-vpn { };
  };
  programs._1password-gui = {
    enable = true;
    polkitPolicyOwners = [ "gec" ];
    # Browser binary names allowed to connect to 1Password (writes
    # /etc/1password/custom_allowed_browsers, see 1Password docs).
    customAllowedBrowsers = [ "helium" ];
  };
  programs.happ.enable = true;

  # System-level desktop utilities not owned by home-manager.
  environment.systemPackages = with pkgs; [
    adwaita-icon-theme
    gnome-themes-extra
    grim
    slurp
    wl-clipboard
    pwvucontrol
    playerctl
    libnotify
  ];
}
