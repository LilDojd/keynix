{
  description = "Keyboards declared in Nix: layouts as text grids, firmware as packages";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    qmk-zsa = {
      url = "git+https://github.com/zsa/qmk_firmware?ref=firmware25&submodules=1&shallow=1";
      flake = false;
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

      flake = {
        sources.zsa = inputs.qmk-zsa;
      };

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
