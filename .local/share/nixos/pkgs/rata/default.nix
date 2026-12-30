{
  lib,
  stdenv,
  fetchFromGitHub,
  bun,
  writableTmpDirAsHomeHook,
  versionCheckHook,
}:

let
  pname = "rata";
  version = "0.14.1";

  src = fetchFromGitHub {
    owner = "eyenalxai";
    repo = "rata";
    tag = "v${version}";
    hash = "sha256-4zRRdeQCm7PvMNWvaCHX1kXkjeKOGUqIa+AcAWL5NPQ=";
  };

  node_modules = stdenv.mkDerivation {
    pname = "${pname}-node_modules";
    inherit version src;

    nativeBuildInputs = [
      bun
      writableTmpDirAsHomeHook
    ];

    dontConfigure = true;

    buildPhase = ''
      runHook preBuild
      export BUN_INSTALL_CACHE_DIR=$(mktemp -d)
      # Keep the dependency set platform-independent across both hosts.
      bun install \
        --frozen-lockfile \
        --ignore-scripts \
        --no-progress \
        --production \
        --os='*' \
        --cpu='*' \
        --libc='*'
      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall
      mkdir -p $out
      cp -R ./node_modules $out/node_modules
      runHook postInstall
    '';

    dontFixup = true;
    outputHash = "sha256-R2ewMNBGuHM1ycru7T+uL9TrddW9bZ5fV0+fK+pLfXo=";
    outputHashMode = "recursive";
  };
in
stdenv.mkDerivation {
  inherit pname version src;

  nativeBuildInputs = [
    bun
  ];

  configurePhase = ''
    runHook preConfigure
    cp -R ${node_modules}/node_modules .
    runHook postConfigure
  '';

  buildPhase = ''
    runHook preBuild
    bun compile --asset drizzle --outfile rata src/main.ts
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 rata $out/bin/rata
    runHook postInstall
  '';

  # Strip would remove the embedded JS bundle.
  dontStrip = true;

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    description = "Linear issue tracking for agent workflows: triage, tickets and wayfinding from the terminal";
    homepage = "https://github.com/eyenalxai/rata";
    changelog = "https://github.com/eyenalxai/rata/releases/tag/v${version}";
    license = lib.licenses.mit;
    mainProgram = "rata";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
}
