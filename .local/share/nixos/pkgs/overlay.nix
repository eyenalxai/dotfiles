{ iyakkiSrc }:
final: _prev:
{
  localPackages = {
    amnezia-vpn = final.callPackage ./amnezia-vpn { };
    bun = final.callPackage ./bun { };
    happ-desktop = final.callPackage ./happ-desktop { };
    helium-browser = final.callPackage ./helium-browser { };
    hex = final.callPackage ./hex { };
    iyakki = final.callPackage ./iyakki { inherit iyakkiSrc; };
    opencode = final.callPackage ./opencode { };
    opencode-desktop = final.callPackage ./opencode-desktop {
      inherit (final.localPackages) opencode;
    };
    procheiro = final.callPackage ./procheiro { };
    rata = final.callPackage ./rata {
      inherit (final.localPackages) bun;
    };
  };
}
