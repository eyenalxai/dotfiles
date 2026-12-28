{
  lib,
  rustPlatform,
  fetchFromGitHub,
  makeBinaryWrapper,
  coreutils,
  jq,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "browse";
  version = "0.5.2";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "anomalyco";
    repo = "browse";
    tag = "v${finalAttrs.version}";
    hash = "sha256-iBB/EIO26eVXk3vTFGhW9DHTcRnjBRnCRKzoJiEWYOs=";
  };

  sourceRoot = "${finalAttrs.src.name}/rust";

  cargoHash = "sha256-SJb5of8n6d6TUn5Zedi+X5iIFMxLjkcSyQnfiIoT/Xk=";

  cargoBuildFlags = [
    "--locked"
    "-p"
    "browse"
    "--bin"
    "browse"
  ];

  patches = [ ./nix-managed.patch ];

  # Integration tests launch real browsers and exercise self-updates; the
  # install check below covers the version and MCP handshake.
  doCheck = false;

  nativeBuildInputs = [ makeBinaryWrapper ];

  env = {
    BROWSE_VERSION = finalAttrs.version;
  };

  nativeInstallCheckInputs = [
    coreutils
    jq
  ];

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck

    export HOME="$TMPDIR/home"
    export OPENCODE_BROWSER_HOME="$TMPDIR/browse-home"
    mkdir -p "$HOME" "$OPENCODE_BROWSER_HOME"

    test "$("$out/bin/browse" --version)" = "${finalAttrs.version}"

    status=0
    printf '%s\n' '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"nixpkgs","version":"1"}}}' \
      | timeout 15 "$out/bin/browse" mcp > "$TMPDIR/initialize.json" || status=$?
    test "$status" -eq 0 || test "$status" -eq 130
    jq -se 'any(.[]; .id == 1 and .result.serverInfo.name == "browse" and .result.serverInfo.version == "${finalAttrs.version}")' \
      "$TMPDIR/initialize.json"

    runHook postInstallCheck
  '';

  postInstall = ''
    install -Dm644 ${finalAttrs.src}/LICENSE $out/share/licenses/browse/LICENSE
    install -Dm644 ${./LICENSE-APACHE-2.0.txt} $out/share/licenses/browse/LICENSE-APACHE-2.0.txt
    install -Dm644 ${./THIRD_PARTY_NOTICES.md} $out/share/licenses/browse/THIRD_PARTY_NOTICES.md

    # Nix owns updates and installs; force background checks off and expose the
    # wrapper itself as the entry point agents and install checks should use.
    wrapProgram $out/bin/browse \
      --set OPENCODE_BROWSER_AUTO_UPDATE off \
      --set OPENCODE_BROWSER_UPDATE_CHECK 0 \
      --set OPENCODE_BROWSER_NIX_ENTRY "$out/bin/browse"
  '';

  meta = {
    description = "MCP server and CLI for using your real Chromium browser from AI agents";
    homepage = "https://github.com/anomalyco/browse";
    changelog = "https://github.com/anomalyco/browse/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    sourceProvenance = with lib.sourceTypes; [ fromSource ];
    mainProgram = "browse";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
