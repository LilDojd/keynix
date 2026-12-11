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
    zapp = {
      url = "github:zsa/zapp";
      flake = false;
    };
  };

  outputs =
    inputs:
    let
      zappFor = pkgs: pkgs.callPackage ./pkgs/zapp.nix { src = inputs.zapp; };
      flakeModule = import ./qmk/module.nix { inherit zappFor; };
    in
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "aarch64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];

      imports = [
        flakeModule
        ./examples/voyager
      ];

      flake = {
        flakeModules.default = flakeModule;
        nixosModules.default = import ./nixos { inherit zappFor; };
        sources.zsa = inputs.qmk-zsa;
      };

      perSystem =
        {
          config,
          pkgs,
          lib,
          ...
        }:
        {
          formatter = pkgs.nixfmt-tree;

          packages.zapp = zappFor pkgs;

          checks.voyager = config.packages.voyager;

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
