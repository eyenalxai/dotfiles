{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  makeWrapper,
  openssl,
  libxkbcommon,
  vulkan-loader,
  alsa-lib,
  alsa-plugins,
  pipewire,
  libva,
  fontconfig,
  wayland,
  libx11,
  libxcb,
  libxcursor,
  libxi,
  libxrandr,
  curl,
  wl-clipboard,
  wtype,
  ffmpeg-headless,
  symlinkJoin,
}:

let
  alsaPlugins = symlinkJoin {
    name = "hex-alsa-plugins";
    paths = [
      "${lib.getLib pipewire}/lib/alsa-lib"
      "${lib.getLib alsa-plugins}/lib/alsa-lib"
    ];
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "hex";
  version = "3.9.1";

  src = fetchurl {
    url = "https://github.com/anomalyco/hex/releases/download/v${finalAttrs.version}/hex-${finalAttrs.version}-linux-${if stdenv.hostPlatform.isAarch64 then "arm64" else "x64"}.deb";
    hash = if stdenv.hostPlatform.isAarch64 then
      "sha256-ReZ+hMZqOsbtvYpCECXxawh0XVWbl0/PaSXV/qjee9I="
    else
      "sha256-Xvvbdnp/qwwHMW8J1jee6PBk/ytiqPV9Hm/dqeH3Owk=";
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    makeWrapper
  ];

  # DT_NEEDED: libssl.so.3, libcrypto.so.3, libxkbcommon.so.0, libstdc++.so.6,
  # libm.so.6, libvulkan.so.1, libasound.so.2, libgcc_s.so.1, libc.so.6.
  buildInputs = [
    openssl
    libxkbcommon
    vulkan-loader
    alsa-lib
    stdenv.cc.cc.lib
  ];

  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;
  unpackPhase = ''
    dpkg-deb -x "$src" .
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/libexec/hex $out/bin $out/share
    install -Dm755 usr/bin/hex $out/libexec/hex/hex
    cp -r usr/share/icons $out/share/icons
    install -Dm644 usr/share/licenses/hex/LICENSE $out/share/licenses/hex/LICENSE
    install -Dm644 usr/share/licenses/hex/THIRD_PARTY_NOTICES.md \
      $out/share/licenses/hex/THIRD_PARTY_NOTICES.md

    makeWrapper $out/libexec/hex/hex $out/bin/hex \
      --prefix PATH : ${lib.makeBinPath [ curl wl-clipboard wtype ffmpeg-headless ]} \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [
        openssl
        vulkan-loader
        alsa-lib
        wayland
        libxkbcommon
        fontconfig
        libxcb
        libx11
        libxcursor
        libxi
        libxrandr
        pipewire
        libva
      ]} \
      --set ALSA_PLUGIN_DIR ${alsaPlugins}

    install -Dm644 usr/share/applications/anomaly.hex.desktop \
      $out/share/applications/anomaly.hex.desktop
    substituteInPlace $out/share/applications/anomaly.hex.desktop \
      --replace-fail '/usr/bin/hex' "$out/bin/hex"

    runHook postInstall
  '';

  meta = {
    description = "Local voice dictation for Linux";
    homepage = "https://anoma.ly/hex/";
    license = lib.licenses.mit;
    mainProgram = "hex";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
