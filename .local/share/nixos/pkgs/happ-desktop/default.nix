{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  dpkg,
  makeWrapper,
  libglvnd,
  libX11,
  libXcursor,
  libICE,
  libSM,
  libxkbcommon,
  libxcb,
  xcbutilcursor,
  xcbutilimage,
  xcbutilkeysyms,
  xcbutilrenderutil,
  xcbutilwm,
  wayland,
  dbus,
  fontconfig,
  freetype,
  coreutils,
  iproute2,
  iptables,
  procps,
  net-tools,
  lsb-release,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "happ-desktop";
  version = "4.9.6";

  # Happ is proprietary and only published as prebuilt FHS packages.
  src = fetchurl {
    url = "https://github.com/Happ-proxy/happ-desktop/releases/download/${finalAttrs.version}/Happ.linux.${if stdenv.hostPlatform.isAarch64 then "arm64" else "x64"}.deb";
    hash = if stdenv.hostPlatform.isAarch64 then
      "sha256-K4kr59PEiDqp+qbAfzhJJc/GEs5BRdObMN6SoLy3yXI="
    else
      "sha256-RJAmpeB9gGjOmBLiWNxypZqZzky0NrgWEh5gwLnBltc=";
  };

  nativeBuildInputs = [
    autoPatchelfHook
    dpkg
    makeWrapper
  ];

  buildInputs = [
    libglvnd
    libX11
    libXcursor
    libICE
    libSM
    libxkbcommon
    libxcb
    xcbutilcursor
    xcbutilimage
    xcbutilkeysyms
    xcbutilrenderutil
    xcbutilwm
    wayland
    dbus
    fontconfig
    freetype
    stdenv.cc.cc.lib
  ];

  # Tools the client, daemon, and generated helper scripts shell out to.
  runtimeDeps = [
    coreutils
    iproute2
    iptables
    procps
    net-tools
    lsb-release
  ];

  unpackPhase = ''
    runHook preUnpack
    mkdir root
    dpkg-deb -x "$src" root
    runHook postUnpack
  '';

  dontConfigure = true;
  dontBuild = true;

  passthru = {
    inherit (finalAttrs) runtimeDeps;
  };

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin $out/happ $out/share
    cp -r root/opt/happ/. $out/happ/
    cp -r root/usr/share/. $out/share/

    substituteInPlace $out/share/applications/Happ.desktop \
      --replace-fail "/opt/happ/bin/Happ" "$out/bin/happ"

    # Happ ignores QT_QPA_PLATFORM and falls back to xcb, which cannot start
    # without XWayland on Hyprland; pass the Wayland platform explicitly.
    makeWrapper $out/happ/bin/Happ $out/bin/happ \
      --prefix PATH : ${lib.makeBinPath finalAttrs.runtimeDeps} \
      --add-flags "-platform wayland"
    makeWrapper $out/happ/bin/happd $out/bin/happd \
      --prefix PATH : ${lib.makeBinPath finalAttrs.runtimeDeps}

    runHook postInstall
  '';

  meta = {
    description = "Happ proxy desktop client with TUN daemon";
    homepage = "https://github.com/Happ-proxy/happ-desktop";
    license = lib.licenses.unfree;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    mainProgram = "happ";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
