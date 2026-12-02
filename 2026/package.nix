{ mv }:
mv.tip.stdenvNoCC.mkDerivation (finalAttrs: {
  name = "aoc2026";
  src = ./.;
  nativeBuildInputs = [ mv.versions.zig."0.17.1".hook ];

  dontSetZigDefaultFlags = true;
  zigBuildFlags = [
    "--release=fast"
    "-Dcpu=baseline"
  ];

  passthru.bench = finalAttrs.finalPackage // {
    meta = finalAttrs.finalPackage.meta // {
      mainProgram = "aoc2026-bench";
    };
  };
})
