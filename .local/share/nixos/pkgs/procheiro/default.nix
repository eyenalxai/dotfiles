{
  lib,
  stdenv,
  stdenvNoCC,
  applyPatches,
  autoPatchelfHook,
  makeWrapper,
  cacert,
  blood,
  procheiroSrc,
  writeShellScriptBin,
  wgpu-native,
  vulkan-loader,
  wayland,
  libxkbcommon,
  libxcb,
  freetype,
  harfbuzz,
  fontconfig,
}:

let
  version = "0.3.0";

  src = applyPatches {
    name = "procheiro-src-${version}";
    src = procheiroSrc;
    patches = [ ./blood-0.0.26.patch ];
  };

  wgpuCC = writeShellScriptBin "wgpu-cc" ''
    exec ${blood.cc}/bin/clang \
      -DUI_LINUX_HAS_SHELL=1 -DUI_LINUX_HAS_TEXT=1 -DUI_LINUX_HAS_WGPU=1 \
      -isystem ${lib.getDev wgpu-native}/include \
      -isystem ${lib.getDev freetype}/include/freetype2 \
      -isystem ${lib.getDev harfbuzz}/include/harfbuzz \
      -isystem ${lib.getDev fontconfig}/include \
      -isystem ${lib.getDev libxkbcommon}/include \
      -isystem ${lib.getDev libxcb}/include \
      -isystem ${lib.getDev wayland}/include \
      -L${lib.getLib wgpu-native}/lib \
      -Wl,-rpath,${lib.getLib wgpu-native}/lib \
      "$@"
  '';

  deps = stdenvNoCC.mkDerivation {
    pname = "procheiro-blood-deps";
    inherit version src;
    dontUnpack = true;
    dontFixup = true;
    outputHashMode = "recursive";
    # The fetched package cache contains only source files and marker files,
    # so both platforms produce the same output.
    outputHash = "sha256-88CX6p3KQ/ZebGavBVi3yAS5EwElOB/H9rYEIFjTLPY=";
    nativeBuildInputs = [ blood ];
    env = {
      BLOOD_TOOLCHAIN = "local";
    };
    buildPhase = ''
      runHook preBuild
      export HOME="$TMPDIR/home"
      mkdir -p "$HOME"
      export SSL_CERT_FILE="${cacert}/etc/ssl/certs/ca-bundle.crt"
      export GIT_SSL_CAINFO="$SSL_CERT_FILE"
      mkdir -p work "$out"
      cp -r ${src}/. work/
      chmod -R u+w work
      cd work
      BLOOD_PKG_CACHE="$out" blood pkg fetch
      rm -rf "$out/git"
      runHook postBuild
    '';
    installPhase = ''
      runHook preInstall
      mkdir -p "$out"
      runHook postInstall
    '';
  };
in
stdenv.mkDerivation {
  pname = "procheiro";
  inherit version src;
  dontUnpack = true;
  nativeBuildInputs = [
    blood
    autoPatchelfHook
    makeWrapper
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
  ];
  env = {
    BLOOD_TOOLCHAIN = "local";
    BLOOD_OFFLINE = "1";
    BLOOD_SRC = "${blood.source}";
    BLOOD_CC = "${wgpuCC}/bin/wgpu-cc";
  };
  buildPhase = ''
    runHook preBuild
    export HOME="$TMPDIR/home"
    mkdir -p "$HOME"
    cp -r ${src} "$TMPDIR/source"
    chmod -R u+w "$TMPDIR/source"
    cd "$TMPDIR/source"
    cp -r ${deps} "$TMPDIR/blood-deps"
    chmod -R u+w "$TMPDIR/blood-deps"
    export BLOOD_PKG_CACHE="$TMPDIR/blood-deps"
    PROCHEIRO_BUILD_TMP="$TMPDIR" bash procheiro/build.sh -o "$TMPDIR/procheiro"
    runHook postBuild
  '';
  installPhase = ''
    runHook preInstall
    # wgpu-native dlopens libvulkan.so.1 at runtime; autoPatchelfHook only adds
    # rpaths for direct DT_NEEDED dependencies, so wrap the binary with the loader.
    install -Dm755 "$TMPDIR/procheiro" "$out/libexec/procheiro"
    makeWrapper "$out/libexec/procheiro" "$out/bin/procheiro" \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ vulkan-loader ]}
    install -Dm644 ${./procheiro.desktop} "$out/share/applications/procheiro.desktop"
    substituteInPlace "$out/share/applications/procheiro.desktop" \
      --replace-fail "TryExec=procheiro" "TryExec=$out/bin/procheiro" \
      --replace-fail "Exec=procheiro" "Exec=$out/bin/procheiro"
    install -Dm644 ${src}/README.md "$out/share/doc/procheiro/README.md"
    runHook postInstall
  '';
  meta = {
    description = "Standalone clipboard history manager for Hyprland on Wayland";
    homepage = "https://github.com/eyenalxai/procheiro";
    mainProgram = "procheiro";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
}
