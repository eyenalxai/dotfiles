{
  lib,
  stdenvNoCC,
  installFonts,
  nerd-font-patcher,
  geist-font,
}:

stdenvNoCC.mkDerivation {
  pname = "geist-mono-nerdfont";
  inherit (geist-font) version;

  __structuredAttrs = true;
  strictDeps = true;
  dontUnpack = true;

  nativeBuildInputs = [
    installFonts
    nerd-font-patcher
  ];

  buildPhase = ''
    runHook preBuild

    work="$(mktemp -d)"
    otfs=(${geist-font}/share/fonts/opentype/GeistMono-*.otf)
    if [ ! -e "''${otfs[0]}" ]; then
      echo "geist-mono-nerdfont: OTF source missing; expected GeistMono-*.otf from ${geist-font}" >&2
      exit 1
    fi
    cp "''${otfs[@]}" "$work"/
    chmod u+w "$work"/*.otf
    mkdir -p patched

    patch_one() {
      f="$1"
      variant="$2"
      nerd-font-patcher --quiet --complete --careful --no-progressbars \
        --makegroups 4 $variant --outputdir "$PWD/patched" "$f"
    }

    export -f patch_one
    export PWD

    for f in "$work"/GeistMono-*.otf; do
      printf '%s\t\n' "$f"
      printf '%s\t--mono\n' "$f"
      printf '%s\t--variable-width-glyphs\n' "$f"
    done | xargs -P "''${NIX_BUILD_CORES:-8}" -d '\n' -I{} \
      bash -c 'IFS=$'"'"'\t'"'"' read -r f v <<< "{}"; patch_one "$f" "$v"'

    rm -rf "$work"

    runHook postBuild
  '';

  meta = {
    description = "Nerd Font patched Geist Mono built from official Geist font files";
    homepage = "https://vercel.com/font";
    license = with lib.licenses; [
      ofl
      mit
      asl20
      cc-by-40
      unlicense
    ];
    platforms = lib.platforms.all;
    sourceProvenance = with lib.sourceTypes; [ binaryBytecode ];
  };
}
