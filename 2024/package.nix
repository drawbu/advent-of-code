{ mv }:
let
  pkgs = mv.tip;
in
pkgs.stdenvNoCC.mkDerivation (finalAttrs: {
  name = "aoc2024";
  src = ./.;
  nativeBuildInputs = [ mv.versions.zig."0.13.0".hook ];

  passthru.shell = pkgs.mkShellNoCC {
    inputsFrom = [ finalAttrs.finalPackage ];
    shellHook = "unset ZIG_GLOBAL_CACHE_DIR"; # set by zig.hook to a sandbox dir
  };
})
