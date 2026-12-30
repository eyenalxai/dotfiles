{
  lib,
  stdenv,
  stdenvNoCC,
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
  src = procheiroSrc;

  uiPackages = [
    wgpu-native
    vulkan-loader
    wayland
    libxkbcommon
    libxcb
    freetype
    harfbuzz
    fontconfig
  ];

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
      ${lib.concatMapStringsSep " " (p: "-L${lib.getLib p}/lib -Wl,-rpath,${lib.getLib p}/lib") uiPackages} \
      "$@"
  '';

  deps = stdenvNoCC.mkDerivation {
    pname = "procheiro-blood-deps";
    version = "0.4.0";
    inherit src;
    dontUnpack = true;
    dontFixup = true;
    outputHashMode = "recursive";
    outputHash =
      {
        x86_64-linux = "sha256-YtSmf3VmljTMg2UHRD2bqnqmc5Wh26lRb9MjexOEWw4=";
        aarch64-linux = "sha256-MEcv5SGuo0NcmmtW41mN1k4GvGquYYdD6cCHJSA1bQM=";
      }
      .${stdenvNoCC.hostPlatform.system}
      or (throw "procheiro: unsupported system ${stdenvNoCC.hostPlatform.system}");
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

  procheiroDev = stdenvNoCC.mkDerivation {
    pname = "procheiro-dev";
    version = "0.4.0";
    inherit src;
    dontUnpack = true;
    nativeBuildInputs = [ blood ];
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
      cp -r ${src} "$TMPDIR/repo"
      chmod -R u+w "$TMPDIR/repo"
      cp -r ${deps} "$TMPDIR/blood-deps"
      chmod -R u+w "$TMPDIR/blood-deps"
      export BLOOD_PKG_CACHE="$TMPDIR/blood-deps"
      cd "$TMPDIR/repo"
      blood build procheiro-dev -o "$TMPDIR/procheiro-dev"
      runHook postBuild
    '';
    installPhase = ''
      runHook preInstall
      install -Dm755 "$TMPDIR/procheiro-dev" "$out/bin/procheiro-dev"
      runHook postInstall
    '';
    meta = {
      description = "Blood developer tool for Procheiro build and checks";
      mainProgram = "procheiro-dev";
    };
  };
in
stdenvNoCC.mkDerivation {
  pname = "procheiro";
  version = "0.4.0";
  inherit src;
  dontUnpack = true;
  nativeBuildInputs = [
    blood
    procheiroDev
    autoPatchelfHook
    makeWrapper
  ];
  buildInputs = uiPackages;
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
    PROCHEIRO_BUILD_TMP="$TMPDIR" procheiro-dev build -o "$TMPDIR/procheiro"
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
