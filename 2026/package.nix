{ mv }:
mv.tip.stdenvNoCC.mkDerivation {
  name = "aoc2026";
  src = ./.;
  nativeBuildInputs = [ mv.versions.zig."0.17.1".hook ];

  dontSetZigDefaultFlags = true;
  zigBuildFlags = [
    "--release=fast"
    "-Dcpu=baseline"
  ];
}
