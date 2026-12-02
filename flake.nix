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
          inherit (pkgs) lib;

          years = lib.attrNames (
            lib.filterAttrs (name: type: type == "directory" && builtins.pathExists ./${name}/package.nix) (
              builtins.readDir ./.
            )
          );
        in
        {
          formatter = pkgs.nixfmt;

          packages = lib.genAttrs years (year: import ./${year}/package.nix { inherit mv; });

          devShells = lib.mapAttrs (
            _: pkg: pkg.shell or (pkgs.mkShellNoCC { inputsFrom = [ pkg ]; })
          ) config.packages;
        };
    };
}
