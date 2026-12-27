{ iyakkiSrc }:
final: _prev:
let
  blood = final.callPackage ./blood { };
  blood_0_0_19 = final.callPackage ./blood { version = "0.0.19"; };
in
{
  localPackages = {
    amnezia-vpn = final.callPackage ./amnezia-vpn { };
    blood = blood;
    blood_0_0_19 = blood_0_0_19;
    bun = final.callPackage ./bun { };
    geist-font = final.callPackage ./geist-font { };
    geist-mono-nerdfont = final.callPackage ./geist-mono-nerdfont { };
    happ-desktop = final.callPackage ./happ-desktop { };
    helium-browser = final.callPackage ./helium-browser { };
    hex = final.callPackage ./hex { };
    iyakki = final.callPackage ./iyakki {
      inherit iyakkiSrc blood_0_0_19;
    };
    opencode = final.callPackage ./opencode { };
    opencode-desktop = final.callPackage ./opencode-desktop {
      inherit (final.localPackages) opencode;
    };
    procheiro = final.callPackage ./procheiro { inherit blood_0_0_19; };
    rata = final.callPackage ./rata {
      inherit (final.localPackages) bun;
    };
    tinos = final.callPackage ./tinos { };
  };
}
