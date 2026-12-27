{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
}:

stdenvNoCC.mkDerivation {
  pname = "tinos";
  version = "1.340";

  src = fetchFromGitHub {
    owner = "googlefonts";
    repo = "tinos";
    rev = "4106aab86ddefe26d58a69745e04ae9479d22993";
    hash = "sha256-Wpb99wFIAajbCLwqtGn73ex7DcGmwAOOROGeKGXK3m0=";
  };

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    install -d "$out/share/fonts/truetype/Tinos"
    install -m644 fonts/ttf/Tinos-*.ttf "$out/share/fonts/truetype/Tinos/"
    install -Dm644 OFL.txt "$out/share/licenses/tinos/OFL.txt"

    runHook postInstall
  '';

  meta = {
    description = "Serif font metrically compatible with Times New Roman";
    homepage = "https://fonts.google.com/specimen/Tinos";
    license = lib.licenses.ofl;
    platforms = lib.platforms.all;
    sourceProvenance = with lib.sourceTypes; [ fromSource ];
  };
}
