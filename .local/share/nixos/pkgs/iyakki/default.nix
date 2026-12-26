{
  lib,
  stdenv,
  autoPatchelfHook,
  blood_0_0_19,
  writeShellScriptBin,
  iyakkiSrc,
  wgpu-native,
  vulkan-loader,
  wayland,
  libxkbcommon,
  libxcb,
  freetype,
  harfbuzz,
  fontconfig,
  dbus,
  libass,
  ffmpeg_9,
  pipewire,
  alsa-lib,
}:

let
  wgpuCC = writeShellScriptBin "wgpu-cc" ''
    exec ${blood_0_0_19.cc}/bin/clang \
      -DUI_LINUX_HAS_SHELL=1 -DUI_LINUX_HAS_TEXT=1 -DUI_LINUX_HAS_WGPU=1 \
      -isystem ${lib.getDev wgpu-native}/include \
      -isystem ${lib.getDev freetype}/include/freetype2 \
      -isystem ${lib.getDev harfbuzz}/include/harfbuzz \
      -isystem ${lib.getDev fontconfig}/include \
      -isystem ${lib.getDev libxkbcommon}/include \
      -isystem ${lib.getDev libxcb}/include \
      -isystem ${lib.getDev wayland}/include \
      -isystem ${lib.getDev dbus}/include/dbus-1.0 \
      -isystem ${lib.getLib dbus}/lib/dbus-1.0/include \
      -isystem ${lib.getDev pipewire}/include/pipewire-0.3 \
      -isystem ${lib.getDev pipewire}/include/spa-0.2 \
      -isystem ${lib.getDev ffmpeg_9}/include \
      -isystem ${lib.getDev libass}/include \
      -isystem ${lib.getDev alsa-lib}/include \
      -L${lib.getLib wgpu-native}/lib \
      -L${lib.getLib ffmpeg_9}/lib \
      -L${lib.getLib libass}/lib \
      -L${lib.getLib pipewire}/lib \
      -L${lib.getLib alsa-lib}/lib \
      -L${lib.getLib dbus}/lib \
      -Wl,-rpath,${lib.getLib wgpu-native}/lib \
      "$@"
  '';
in
stdenv.mkDerivation {
  pname = "iyakki";
  version = "0.1.0";

  dontUnpack = true;
  nativeBuildInputs = [
    blood_0_0_19
    autoPatchelfHook
  ];
  buildInputs = [
    wgpu-native
    vulkan-loader
    wayland
    libxkbcommon
    libxcb
    freetype
    harfbuzz
    fontconfig
    dbus
    libass
    ffmpeg_9
    pipewire
    alsa-lib
  ];
  env = {
    BLOOD_TOOLCHAIN = "local";
    BLOOD_OFFLINE = "1";
    BLOOD_CC = "${wgpuCC}/bin/wgpu-cc";
  };
  buildPhase = ''
    runHook preBuild
    export HOME="$TMPDIR/home"
    mkdir -p "$HOME"
    cp -r ${iyakkiSrc} "$TMPDIR/src"
    chmod -R u+w "$TMPDIR/src"
    cd "$TMPDIR/src"
    blood build iyakki.main -o "$TMPDIR/iyakki"
    runHook postBuild
  '';
  installPhase = ''
    runHook preInstall
    install -Dm755 "$TMPDIR/iyakki" "$out/bin/iyakki"
    install -Dm644 "$TMPDIR/src/packaging/iyakki.desktop" "$out/share/applications/iyakki.desktop"
    substituteInPlace "$out/share/applications/iyakki.desktop" \
      --replace-fail "Exec=iyakki %U" "Exec=$out/bin/iyakki %U" \
      --replace-fail "TryExec=iyakki" "TryExec=$out/bin/iyakki"
    install -Dm644 "$TMPDIR/src/app/assets/icons/play.svg" "$out/share/icons/hicolor/scalable/apps/iyakki.svg"
    install -Dm644 "$TMPDIR/src/app/assets/LICENSE" "$out/share/licenses/iyakki/assets-LICENSE"
    install -Dm644 "$TMPDIR/src/NOTICE" "$out/share/licenses/iyakki/NOTICE"
    install -Dm644 "$TMPDIR/src/THIRD_PARTY_NOTICES.md" "$out/share/licenses/iyakki/THIRD_PARTY_NOTICES.md"
    install -Dm644 "$TMPDIR/src/README.md" "$out/share/doc/iyakki/README.md"
    runHook postInstall
  '';
  meta = {
    description = "Local video player for Linux/Wayland on Hyprland";
    homepage = "https://github.com/eyenalxai/iyakki";
    mainProgram = "iyakki";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
}
