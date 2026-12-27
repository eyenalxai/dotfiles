{ geist-font }:

geist-font.overrideAttrs (old: {
  pname = "geist-font-core";

  postInstall = (old.postInstall or "") + ''
    # Keep only the core static TrueType faces for Geist and Geist Mono.
    # Upstream installs OTF, static TTF, variable TTF, Geist Serif variants and
    # Geist Pixel, which duplicate family entries and make plain serif
    # resolution non-deterministic in fontconfig.
    rm -f $out/share/fonts/opentype/*.otf
    rm -f $out/share/fonts/truetype/*'['*.ttf
    rm -f $out/share/fonts/truetype/GeistSerif-*.ttf
    rm -f $out/share/fonts/truetype/GeistPixel-*.ttf
    rmdir $out/share/fonts/opentype 2>/dev/null || true
  '';
})
