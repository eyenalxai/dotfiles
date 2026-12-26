{
  lib,
  stdenvNoCC,
  fetchurl,
  autoPatchelfHook,
  unzip,
  installShellFiles,
  openssl,
}:

let
  system = stdenvNoCC.hostPlatform.system;
  sources = {
    x86_64-linux = {
      file = "bun-linux-x64-baseline.zip";
      hash = "sha256-leV+7L4V1FcLA1O60Onu4zZWyKTlM67oZ3ga2+LacB0=";
    };
    aarch64-linux = {
      file = "bun-linux-aarch64.zip";
      hash = "sha256-JPAjC8twdHz0iSAZeiK6TgV9Z2NjgaOnZLanf3Bi8Vk=";
    };
  };
  source = sources.${system} or (throw "bun: unsupported system ${system}");
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "bun";
  version = "1.5.0";

  src = fetchurl {
    url = "https://github.com/oven-sh/bun/releases/download/bun-v${finalAttrs.version}/${source.file}";
    hash = source.hash;
  };

  strictDeps = true;
  nativeBuildInputs = [
    unzip
    installShellFiles
  ]
  ++ lib.optionals stdenvNoCC.hostPlatform.isLinux [ autoPatchelfHook ];
  buildInputs = [ openssl ];

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 ./bun $out/bin/bun
    ln -s $out/bin/bun $out/bin/bunx

    runHook postInstall
  '';

  postPhases = [ "postPatchelf" ];
  postPatchelf = lib.optionalString (stdenvNoCC.buildPlatform.canExecute stdenvNoCC.hostPlatform) ''
    installShellCompletion --cmd bun \
      --bash <(SHELL="bash" $out/bin/bun completions) \
      --zsh <(SHELL="zsh" $out/bin/bun completions) \
      --fish <(SHELL="fish" $out/bin/bun completions)
  '';

  meta = {
    homepage = "https://bun.sh";
    changelog = "https://bun.sh/blog/bun-v${finalAttrs.version}";
    description = "Incredibly fast JavaScript runtime, bundler, transpiler and package manager – all in one";
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    license = with lib.licenses; [
      mit # bun core
      lgpl21Only # javascriptcore and webkit
    ];
    mainProgram = "bun";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
