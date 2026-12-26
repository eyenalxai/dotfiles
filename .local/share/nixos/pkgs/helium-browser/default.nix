{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  alsa-lib,
  at-spi2-atk,
  at-spi2-core,
  atk,
  cairo,
  cups,
  dbus,
  expat,
  fontconfig,
  freetype,
  gdk-pixbuf,
  glib,
  gtk3,
  libGL,
  libgbm,
  libdrm,
  libX11,
  libxcb,
  libXcomposite,
  libXdamage,
  libXext,
  libXfixes,
  libXrandr,
  libXrender,
  libXi,
  libXcursor,
  libXft,
  libXScrnSaver,
  libXtst,
  libSM,
  libICE,
  libXt,
  libxkbcommon,
  libxshmfence,
  nspr,
  nss,
  pango,
  pipewire,
  libpulseaudio,
  libva,
  vulkan-loader,
  xdg-utils,
  coreutils,
  wayland,
  libuuid,
  libxml2,
  libkrb5,
  snappy,
  systemd,
  zlib,
}:

let
  system = stdenv.hostPlatform.system;
  sources = {
    x86_64-linux = {
      arch = "x86_64_linux";
      hash = "sha256-Bez6BMWjKXBGFWr8y3LDli0hCPpG2VZjmeA6dj0/0/o=";
    };
    aarch64-linux = {
      arch = "arm64_linux";
      hash = "sha256-OnyFcFCY4c+exTlobpVKfqtKsaY5QC0fG9nlJBC7QQ8=";
    };
  };
  source = sources.${system} or (throw "helium-browser: unsupported system ${system}");
in
stdenv.mkDerivation (finalAttrs: {
  pname = "helium-browser";
  version = "0.23.4.1";

  # Official prebuilt release; Helium is not compiled from source.
  src = fetchurl {
    url = "https://github.com/imputnet/helium-linux/releases/download/${finalAttrs.version}/helium-${finalAttrs.version}-${source.arch}.tar.xz";
    hash = source.hash;
  };

  sourceRoot = "helium-${finalAttrs.version}-${source.arch}";

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
  ];

  buildInputs = [
    alsa-lib
    at-spi2-atk
    at-spi2-core
    atk
    cairo
    cups
    dbus
    expat
    fontconfig
    freetype
    gdk-pixbuf
    glib
    gtk3
    libGL
    libgbm
    libdrm
    libX11
    libxcb
    libXcomposite
    libXdamage
    libXext
    libXfixes
    libXrandr
    libXrender
    libXi
    libXcursor
    libXft
    libXScrnSaver
    libXtst
    libSM
    libICE
    libXt
    libxkbcommon
    libxshmfence
    nspr
    nss
    pango
    pipewire
    libpulseaudio
    libva
    vulkan-loader
    wayland
    libuuid
    libxml2
    libkrb5
    snappy
    systemd
    zlib
  ];

  # Optional Qt file-dialog shims are only loaded when Qt is present.
  autoPatchelfIgnoreMissingDeps = [
    "libQt5Core.so.5"
    "libQt5Gui.so.5"
    "libQt5Widgets.so.5"
    "libQt6Core.so.6"
    "libQt6Gui.so.6"
    "libQt6Widgets.so.6"
  ];

  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin $out/opt/helium $out/share/applications \
      $out/share/icons/hicolor/256x256/apps
    cp -r . $out/opt/helium

    makeWrapper $out/opt/helium/helium $out/bin/helium \
      --prefix LD_LIBRARY_PATH : "$out/opt/helium:${lib.makeLibraryPath [ libGL libva pipewire alsa-lib libpulseaudio vulkan-loader gtk3 gdk-pixbuf ]}" \
      --prefix PATH : ${lib.makeBinPath [ xdg-utils coreutils ]} \
      --add-flags "--ozone-platform-hint=auto" \
      --add-flags "--enable-features=WaylandWindowDecorations"

    substituteInPlace helium.desktop \
      --replace-fail "Exec=helium" "Exec=$out/bin/helium"

    install -Dm644 helium.desktop $out/share/applications/helium.desktop
    install -Dm644 product_logo_256.png $out/share/icons/hicolor/256x256/apps/helium.png

    runHook postInstall
  '';

  meta = {
    description = "Private, fast, and honest web browser based on Chromium";
    homepage = "https://helium.computer";
    license = lib.licenses.gpl3Only;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    mainProgram = "helium";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
