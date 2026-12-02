{ mv }:
mv.tip.stdenvNoCC.mkDerivation {
  name = "aoc2025";
  src = ./.;
  nativeBuildInputs = [ mv.versions.zig."0.15.2".hook ];
}
