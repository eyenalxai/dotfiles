{
  fetchzip,
  proton-ge-bin,
  stdenv,
}:

let
  version = "GE-Proton11-20";
  arch = if stdenv.hostPlatform.isAarch64 then "aarch64" else "x86_64";
  hashes = {
    x86_64 = "sha256-uc5/ZGYB2IMo8oVQbzygurX/45JOjYEogs2dVX9Cq0c=";
    aarch64 = "sha256-FYxnTJ9+ScaJ60n6HIi8unTJl/F5W/Adn6Lr7lP75D0=";
  };
in
proton-ge-bin.overrideAttrs (_: {
  inherit version;
  src = fetchzip {
    url = "https://github.com/GloriousEggroll/proton-ge-custom/releases/download/${version}/${version}-${arch}.tar.gz";
    hash = hashes.${arch};
  };
  toolName = "${version}-${arch}";
})
