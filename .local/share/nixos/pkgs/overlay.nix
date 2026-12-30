{ iyakkiSrc, procheiroSrc }:
final: prev:
let
  blood = final.callPackage ./blood { };
  # Procheiro still targets Blood 0.0.24; keep that compiler for its build.
  procheiroBlood = final.callPackage ./blood { version = "0.0.24"; };
in
{
  wgpu-native = prev.wgpu-native.overrideAttrs (old: {
    nativeBuildInputs =
      (old.nativeBuildInputs or [ ])
      ++ final.lib.optional final.stdenv.hostPlatform.isLinux final.patchelf;
    postFixup =
      (old.postFixup or "")
      + final.lib.optionalString final.stdenv.hostPlatform.isLinux ''
        patchelf --add-rpath ${final.lib.makeLibraryPath [ final.vulkan-loader ]} $out/lib/libwgpu_native.so
      '';
  });
  localPackages = {
    amnezia-vpn = final.callPackage ./amnezia-vpn { };
    blood = blood;
    browse = final.callPackage ./browse { };
    bun = final.callPackage ./bun { };
    desktop-volume = final.callPackage ./desktop-volume { };
    geist-font = final.callPackage ./geist-font { };
    # The patcher needs the original OTF faces from nixpkgs, not the pruned local font.
    geist-mono-nerdfont = final.callPackage ./geist-mono-nerdfont {
      geist-font = prev.geist-font;
    };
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
    procheiro = final.callPackage ./procheiro {
      blood = procheiroBlood;
      inherit procheiroSrc;
    };
    proton-ge = final.callPackage ./proton-ge { };
    rata = final.callPackage ./rata {
      inherit (final.localPackages) bun;
    };
    tinos = final.callPackage ./tinos { };
  };
}
