{
  lib,
  stdenv,
  stdenvNoCC,
  fetchurl,
  autoPatchelfHook,
  cacert,
  blood_0_0_19,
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
  src = fetchurl {
    url = "https://github.com/eyenalxai/procheiro/archive/refs/tags/v0.2.0.tar.gz";
    hash = "sha256-QCgttEmiMboyKmqNVOkTskCLbLFurEn/lB3231QHwL4=";
  };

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
      -L${lib.getLib wgpu-native}/lib \
      -Wl,-rpath,${lib.getLib wgpu-native}/lib \
      "$@"
  '';

  bloodSource = stdenvNoCC.mkDerivation {
    pname = "blood-source-c6c40ac";
    version = "0.0.19";
    src = fetchurl {
      url = "https://github.com/anomalyco/blood/archive/c6c40ac9fc8c09987c90d1bf3676a7407b7cc3ef.tar.gz";
      hash = "sha256-tTiiSiLqgOioB4k9GsG7pCjOkWIFGEOeuj8Al2tSAIY=";
    };
    dontBuild = true;
    dontFixup = true;
    installPhase = ''
      mkdir -p "$out"
      cp -r . "$out/"
    '';
  };

  deps = stdenvNoCC.mkDerivation {
    pname = "procheiro-blood-deps";
    version = "0.2.0";
    inherit src;
    dontUnpack = false;
    dontFixup = true;
    outputHashMode = "recursive";
    outputHash =
      {
        x86_64-linux = "sha256-ghmOy2YVzwrvcBq0HSaPyR89Ja27GHcdR9lUXuLVnDU=";
        aarch64-linux = "sha256-PK6gmFnk58yfLUweVGxQeoqEg8vvo7FgUCDOu6rXbgE=";
      }
      .${stdenvNoCC.hostPlatform.system}
      or (throw "procheiro: unsupported system ${stdenvNoCC.hostPlatform.system}");
    nativeBuildInputs = [ blood_0_0_19 ];
    env = {
      BLOOD_TOOLCHAIN = "local";
    };
    buildPhase = ''
      runHook preBuild
      export HOME="$TMPDIR/home"
      mkdir -p "$HOME"
      export SSL_CERT_FILE="${cacert}/etc/ssl/certs/ca-bundle.crt"
      export GIT_SSL_CAINFO="$SSL_CERT_FILE"
      mkdir -p "$out"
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
  version = "0.2.0";
  inherit src;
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
  ];
  env = {
    BLOOD_TOOLCHAIN = "local";
    BLOOD_OFFLINE = "1";
    BLOOD_SRC = "${bloodSource}";
    BLOOD_CC = "${wgpuCC}/bin/wgpu-cc";
    PROCHEIRO_BUILD_TMP = "$TMPDIR";
  };
  buildPhase = ''
    runHook preBuild
    export HOME="$TMPDIR/home"
    mkdir -p "$HOME"
    cp -r ${deps} "$TMPDIR/blood-deps"
    chmod -R u+w "$TMPDIR/blood-deps"
    export BLOOD_PKG_CACHE="$TMPDIR/blood-deps"
    bash procheiro/build.sh -o "$TMPDIR/procheiro"
    runHook postBuild
  '';
  installPhase = ''
    runHook preInstall
    install -Dm755 "$TMPDIR/procheiro" "$out/bin/procheiro"
    install -Dm644 ${./procheiro.desktop} "$out/share/applications/procheiro.desktop"
    substituteInPlace "$out/share/applications/procheiro.desktop" \
      --replace-fail "TryExec=procheiro" "TryExec=$out/bin/procheiro" \
      --replace-fail "Exec=procheiro" "Exec=$out/bin/procheiro"
    install -Dm644 README.md "$out/share/doc/procheiro/README.md"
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
