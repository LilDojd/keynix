{ zappFor }:
{ lib, flake-parts-lib, ... }:
let
  inherit (lib) mkOption types;
  render = import ./render.nix { inherit lib; };

  layoutKeyCount =
    keyboard:
    let
      dir = "${keyboard.source}/keyboards/${keyboard.keyboard}";
      info = lib.importJSON (
        if builtins.pathExists "${dir}/keyboard.json" then "${dir}/keyboard.json" else "${dir}/info.json"
      );
      layout = info.layout_aliases.${keyboard.layout} or keyboard.layout;
    in
    builtins.length info.layouts.${layout}.layout;

  checked =
    name: keyboard:
    let
      expected = layoutKeyCount keyboard;
      grids =
        lib.listToAttrs (map (layer: lib.nameValuePair "layer `${layer.name}`" layer.keys) keyboard.layers)
        // lib.optionalAttrs (keyboard.chordalHoldLayout != null) {
          chordalHoldLayout = keyboard.chordalHoldLayout;
        };
      wrong = lib.filterAttrs (_: count: count != expected) (lib.mapAttrs (_: render.keyCount) grids);
    in
    if wrong == { } then
      keyboard
    else
      throw "keynix.qmk.keyboards.${name}: ${keyboard.layout} takes ${toString expected} keys, but ${
        lib.concatStringsSep ", " (lib.mapAttrsToList (grid: count: "${grid} has ${toString count}") wrong)
      }";
in
{
  options.perSystem = flake-parts-lib.mkPerSystemOption (
    { config, pkgs, ... }:
    let
      package =
        name: declared:
        let
          keyboard = checked name declared;
        in
        pkgs.callPackage ./firmware.nix {
          inherit name;
          zapp = zappFor pkgs;
          inherit (keyboard) source keyboard;
          version = keyboard.id;
          keymap = pkgs.linkFarm "${name}-keymap" (
            {
              "keymap.c" = pkgs.writeText "keymap.c" (render.keymapC keyboard);
              "config.h" = pkgs.writeText "config.h" (render.configH keyboard.defines);
              "rules.mk" = pkgs.writeText "rules.mk" (render.rulesMk keyboard.rules);
            }
            // lib.optionalAttrs (keyboard.modules != [ ]) {
              "keymap.json" = pkgs.writeText "keymap.json" (builtins.toJSON { inherit (keyboard) modules; });
            }
          );
        };
    in
    {
      options.keynix.qmk.keyboards = mkOption {
        type = types.attrsOf (types.submodule (import ./options.nix { inherit lib render; }));
        default = { };
        description = "QMK keyboards to build firmware for.";
      };

      config.packages = lib.mapAttrs package config.keynix.qmk.keyboards;
    }
  );
}
