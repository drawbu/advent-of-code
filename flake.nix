{
  inputs = {
    flake-parts.url = "github:hercules-ci/flake-parts";
    multiverse.url = "github:fzakaria/nixpkgs-multiverse";
  };

  outputs =
    inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      perSystem =
        { config, system, ... }:
        let
          mv = inputs.multiverse.multiverse.${system};
          pkgs = mv.tip;

          pkgs2023 = mv.at "25.05"; # last with gcc12Stdenv
        in
        {
          formatter = pkgs.nixfmt;

          devShells = {
            "2022" = pkgs.mkShell {
              inputsFrom = [ config.packages."2022" ];
            };

            "2023" = pkgs2023.mkShell.override { stdenv = pkgs2023.gcc12Stdenv; } {
              inputsFrom = [ config.packages."2023" ];
              packages =
                with pkgs2023;
                lib.optionals stdenv.isLinux [
                  gdb
                  ltrace
                  valgrind
                ];
            };

            "2024" = pkgs.mkShellNoCC {
              inputsFrom = [ config.packages."2024" ];
              shellHook = "unset ZIG_GLOBAL_CACHE_DIR"; # set by zig.hook to a sandbox dir
            };

            "2025" = pkgs.mkShellNoCC {
              inputsFrom = [ config.packages."2025" ];
            };

            "2026" = pkgs.mkShellNoCC {
              inputsFrom = [ config.packages."2026" ];
            };
          };

          packages = {
            "2022" = pkgs.buildGoModule {
              name = "aoc2022";
              version = "1.0.0";
              src = ./2022;
              vendorHash = null;
            };

            "2023" = pkgs2023.gcc12Stdenv.mkDerivation {
              name = "aoc2023";
              src = ./2023;

              buildInputs = with pkgs2023; [ criterion ];

              hardeningDisable = [
                "format"
                "fortify"
              ];
              env.PREFIX = "${placeholder "out"}";
              enableParallelBuilding = true;
            };

            "2024" = pkgs.stdenvNoCC.mkDerivation {
              name = "aoc2024";
              src = ./2024;
              nativeBuildInputs = [ mv.versions.zig."0.13.0".hook ];
            };

            "2025" = pkgs.stdenvNoCC.mkDerivation {
              name = "aoc2025";
              src = ./2025;
              nativeBuildInputs = [ mv.versions.zig."0.15.2".hook ];
            };

            "2026" = pkgs.stdenvNoCC.mkDerivation {
              name = "aoc2026";
              src = ./2026;
              nativeBuildInputs = [ mv.versions.zig."0.17.1".hook ];
            };
          };
        };
    };
}
