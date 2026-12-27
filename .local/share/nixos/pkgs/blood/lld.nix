{
  lib,
  lld,
  symlinkJoin,
  wrapBintoolsWith,
}:
symlinkJoin {
  name = "blood-lld-${lld.version}";
  paths = [ lld ];
  postBuild = ''
    ln -sf ${wrapBintoolsWith { bintools = lld; }}/bin/ld.lld "$out/bin/ld.lld"
  '';
  meta = {
    inherit (lld.meta) license platforms;
    priority = (lld.meta.priority or lib.meta.defaultPriority) + 1;
    description = "LLD linker that records a runtime search path for each Nix library it links";
  };
}
