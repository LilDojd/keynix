{
  description = "Keyboards declared in Nix: layouts as text grids, firmware as packages";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
  };

  outputs =
    inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "aarch64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];

      perSystem =
        { pkgs, lib, ... }:
        {
          formatter = pkgs.nixfmt-tree;

          checks.render-tests =
            let
              failures = lib.runTests (import ./tests/render.nix { inherit lib; });
            in
            pkgs.runCommand "render-tests" { } (
              if failures == [ ] then "touch $out" else throw (lib.generators.toPretty { } failures)
            );
        };
    };
}
