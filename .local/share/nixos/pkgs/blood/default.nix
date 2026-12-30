{
  version ? "0.0.28",
  lib,
  stdenvNoCC,
  fetchurl,
  fetchFromGitHub,
  autoPatchelfHook,
  callPackage,
  clang,
  lld,
  git,
  runtimeShell,
}:
let
  releases = {
    "0.0.24" = {
      commit = "41b020de0f8213cccfbd1d538d937ca0eb4b9c1a";
      sourceHash = "sha256-iLFovwUeOrIohBL1ucCvyhvwCU0q/QbEeVhTmy5f83M=";
      archives = {
        x86_64-linux = {
          file = "blood-0.0.24-linux-x86_64.tar.gz";
          hash = "sha256-4XqHNlnY77yLdypQ/f2l1MqjSRjwPWm3u8UZAorO2pQ=";
        };
        aarch64-linux = {
          file = "blood-0.0.24-linux-arm64.tar.gz";
          hash = "sha256-ZosQD6M60YpuzQaXe/dYwMJOzNzfLqj4E9N9g8f0g9k=";
        };
      };
    };

    "0.0.26" = {
      commit = "5e39bf1df33b6f948a10ad29dc8060682bf0233d";
      sourceHash = "sha256-HQdj0UvUekbx+k2jWiTTFpbZkV0RNyBfunzKDUxFvcw=";
      archives = {
        x86_64-linux = {
          file = "blood-0.0.26-linux-x86_64.tar.gz";
          hash = "sha256-SNhVlUCDERKuNdVpnbmQ7sUXZWbu6OOsKVBf005iweY=";
        };
        aarch64-linux = {
          file = "blood-0.0.26-linux-arm64.tar.gz";
          hash = "sha256-Xft1E8lRuAaqMsr2wr/t79B+UJVxY0Yk9fJwYq0hmHA=";
        };
      };
    };

    "0.0.28" = {
      commit = "c3b7430d145ebedb7248e0b92a86780d14c8c211";
      sourceHash = "sha256-zrrGGLIhVESmj6Yd/4zyQJtJrrpoHn4gO2+DwNsaMEE=";
      archives = {
        x86_64-linux = {
          file = "blood-0.0.28-linux-x86_64.tar.gz";
          hash = "sha256-ZyL0jsBAcBdZXAU5aCB3EyOFYHcQ8WV+N2aISmSDNls=";
        };
        aarch64-linux = {
          file = "blood-0.0.28-linux-arm64.tar.gz";
          hash = "sha256-ZXYQ82osCwQUimUfLxMI9Y7zBOEfKZGkt+CtIgfbG84=";
        };
      };
    };
  };

  release = releases.${version} or (throw "blood: unsupported version ${version}");
  system = stdenvNoCC.hostPlatform.system;
  archive = release.archives.${system} or (throw "blood: unsupported system ${system}");

  src = fetchurl {
    url = "https://github.com/anomalyco/blood/releases/download/v${version}/${archive.file}";
    inherit (archive) hash;
  };

  source = fetchFromGitHub {
    owner = "anomalyco";
    repo = "blood";
    rev = release.commit;
    hash = release.sourceHash;
  };

  cc = callPackage ./cc.nix { inherit clang; };
  linker = callPackage ./lld.nix { inherit lld; };
  fallbackPath = lib.makeBinPath [
    git
    linker
    cc
  ];

  unwrapped = stdenvNoCC.mkDerivation {
    pname = "blood-unwrapped";
    inherit version src;

    dontUnpack = true;
    dontBuild = true;
    dontStrip = true;
    dontFixup = true;
    dontPatchELF = true;
    dontAutoPatchelf = true;

    nativeBuildInputs = [ autoPatchelfHook ];

    installPhase = ''
      runHook preInstall

      libexec="$out/libexec/blood"
      mkdir -p "$libexec"
      tar -xzf "$src" -C "$libexec" --no-same-owner --exclude=./std-store --exclude=std-store
      chmod 0755 "$libexec/blood" "$libexec/blood-dev"
      autoPatchelf "$libexec/blood" "$libexec/blood-dev"
      chmod 0555 "$libexec/blood" "$libexec/blood-dev"

      # The sealed standard-library store matches one exact compiler binary,
      # so rebuild it after patching the release binaries for Nix.
      seal="$TMPDIR/seal"
      mkdir -p "$seal/home" "$seal/tmp"
      cp -R --no-preserve=mode ${source} "$seal/source"
      (
        cd "$seal/source"
        PATH="$PATH:${fallbackPath}" HOME="$seal/home" TMPDIR="$seal/tmp" \
          BLOOD_TOOLCHAIN=local BLOOD_STD_STORE=0 BLOOD_OBJ_CACHE=0 \
          "$libexec/blood" build --std-store "$libexec/std-store"
      )
      test -s "$libexec/std-store/sysroot.k2"

      runHook postInstall
    '';
  };
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "blood";
  inherit version;

  dontUnpack = true;
  dontBuild = true;
  dontFixup = true;

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/bin"
    ln -s ${unwrapped}/libexec "$out/libexec"
    for program in blood blood-dev; do
      substitute ${./wrapper.sh} "$out/bin/$program" \
        --replace-fail '#!/usr/bin/env bash' '#!${runtimeShell}' \
        --replace-fail '@program@' "$program" \
        --replace-fail '@fallbackPath@' '${fallbackPath}' \
        --replace-fail '@git@' '${git}/bin/git' \
        --replace-fail '@defaultCC@' '${cc}/bin/clang' \
        --replace-fail '@libexec@' '${unwrapped}/libexec/blood'
      chmod 0555 "$out/bin/$program"
    done

    runHook postInstall
  '';

  passthru = {
    inherit cc unwrapped source;
    lld = linker;
  };

  meta = {
    description = "Compiler and tools for the Blood programming language";
    homepage = "https://github.com/anomalyco/blood";
    changelog = "https://github.com/anomalyco/blood/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "blood";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
})
