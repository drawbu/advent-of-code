{ mv }:
let
  pkgs = mv.at "25.05"; # last with gcc12Stdenv
in
pkgs.gcc12Stdenv.mkDerivation (finalAttrs: {
  name = "aoc2023";
  src = ./.;

  buildInputs = [ pkgs.criterion ];

  hardeningDisable = [
    "format"
    "fortify"
  ];
  env.PREFIX = "${placeholder "out"}";
  enableParallelBuilding = true;

  passthru.shell = pkgs.mkShell.override { stdenv = pkgs.gcc12Stdenv; } {
    inputsFrom = [ finalAttrs.finalPackage ];
    packages = pkgs.lib.optionals pkgs.stdenv.isLinux [
      pkgs.gdb
      pkgs.ltrace
      pkgs.valgrind
    ];
  };
})
