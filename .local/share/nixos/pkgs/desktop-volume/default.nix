{ lib, stdenvNoCC }:

stdenvNoCC.mkDerivation {
  pname = "desktop-volume";
  version = "0.1.0";

  dontUnpack = true;
  dontBuild = true;
  # Keep the required `#!/usr/bin/env blood` shebang and resolve blood,
  # wpctl, and swayosd-client from the desktop session PATH.
  dontPatchShebangs = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 ${./volume.blood} $out/bin/desktop-volume.blood
    runHook postInstall
  '';

  meta = {
    description = "Blood volume step helper for Hyprland volume keys";
    mainProgram = "desktop-volume.blood";
    platforms = lib.platforms.linux;
  };
}
