{
  lib,
  clang,
}:
clang.override (previous: let
  libcHeaders = "${lib.getDev clang.libc}/include";
  dropFortifyWithoutOptimization = ''
    optimization=
    for param in "''${params[@]}"; do
      case "$param" in
        -O*) optimization="$param" ;;
      esac
    done
    if [[ "$optimization" == -O0 ]]; then
      extraAfter+=(-U_FORTIFY_SOURCE)
    fi
  '';
in {
  extraBuildCommands =
    previous.extraBuildCommands
    + ''
      mkdir "$out/lib"
      ln -s ${lib.getLib clang.cc}/lib/clang "$out/lib/clang"
      cp -rL --no-preserve=mode ${libcHeaders} "$out/include"
      substituteInPlace "$out/nix-support/libc-cflags" --replace-fail ${libcHeaders} "$out/include"
      printf %s ${lib.escapeShellArg dropFortifyWithoutOptimization} >>"$out/nix-support/add-local-cc-cflags-before.sh"
    '';
})
