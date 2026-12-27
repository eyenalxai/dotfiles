{ iyakkiSrc }:
final: _prev:
let
  blood = final.callPackage ./blood { };
in
{
  localPackages = {
    amnezia-vpn = final.callPackage ./amnezia-vpn { };
    blood = blood;
    bun = final.callPackage ./bun { };
    geist-font = final.callPackage ./geist-font { };
    geist-mono-nerdfont = final.callPackage ./geist-mono-nerdfont { };
    happ-desktop = final.callPackage ./happ-desktop { };
    helium-browser = final.callPackage ./helium-browser { };
    hex = final.callPackage ./hex { };
    iyakki = final.callPackage ./iyakki {
      inherit iyakkiSrc blood;
    };
    opencode = final.callPackage ./opencode { };
    opencode-desktop = final.callPackage ./opencode-desktop {
      inherit (final.localPackages) opencode;
    };
    procheiro = final.callPackage ./procheiro { inherit blood; };
    rata = final.callPackage ./rata {
      inherit (final.localPackages) bun;
    };
    tinos = final.callPackage ./tinos { };
  };
}
