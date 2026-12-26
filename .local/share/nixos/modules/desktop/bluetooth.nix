{ ... }:

{
  # Bluetooth and the Adwaita Bluetooth manager on both hosts.
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;
  users.groups.bluetooth = { };
  services.adw-bluetooth.enable = true;
  # The user daemon can start before bluetoothd is ready during activation.
  systemd.user.services.adw-bluetooth-daemon = {
    unitConfig.StartLimitIntervalSec = 0;
    serviceConfig = {
      Restart = "on-failure";
      RestartSec = "2s";
    };
  };
}
