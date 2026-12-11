{ lib, render }:
{ config, ... }:
let
  inherit (lib) mkOption types;

  scalar = types.oneOf [
    types.bool
    types.int
    types.str
  ];

  layer = types.submodule {
    options = {
      name = mkOption {
        type = types.strMatching "[a-z][a-z0-9_]*";
        description = "Layer name. Other layers refer to it in upper case, as in `MO(LOW)`.";
      };
      keys = mkOption {
        type = types.lines;
        description = ''
          Keys in the order the layout macro takes them, separated by whitespace;
          `#` starts a comment. A token is an alias or a QMK keycode written
          without spaces. Letters, digits, F1-F24, `___` (transparent) and `xxx`
          (no key) need no prefix.
        '';
      };
    };
  };
in
{
  options = {
    source = mkOption {
      type = types.path;
      description = "QMK firmware tree to build against, with its submodules.";
    };
    keyboard = mkOption {
      type = types.str;
      example = "zsa/wireless_voyager";
      description = "Keyboard path under `keyboards/` in the firmware tree.";
    };
    layout = mkOption {
      type = types.str;
      default = "LAYOUT";
      description = "Layout macro the layers are written for.";
    };
    layers = mkOption {
      type = types.listOf layer;
      description = "Layers, lowest first.";
    };
    aliases = mkOption {
      type = types.attrsOf types.str;
      default = { };
      example.GUI_A = "MT(MOD_LGUI, KC_A)";
      description = "Short names usable in layer grids.";
    };
    defines = mkOption {
      type = types.attrsOf scalar;
      default = { };
      description = "config.h settings. `true` defines the name bare, `false` undefines it.";
    };
    rules = mkOption {
      type = types.attrsOf scalar;
      default = { };
      description = "rules.mk settings. Booleans become yes/no.";
    };
    modules = mkOption {
      type = types.listOf types.str;
      default = [ ];
      description = "QMK community modules to enable.";
    };
    customKeycodes = mkOption {
      type = types.listOf types.str;
      default = [ ];
      description = "Keycodes handled by code in `extraC`.";
    };
    chordalHoldLayout = mkOption {
      type = types.nullOr types.lines;
      default = null;
      description = "Handedness grid for Chordal Hold: `L`, `R` or `*` per key, in layout order.";
    };
    extraC = mkOption {
      type = types.lines;
      default = "";
      description = "C appended to the generated keymap.c.";
    };

    id = mkOption {
      type = types.str;
      readOnly = true;
      description = "Short hash of the layers. Changes exactly when the layout does.";
    };
    layerIndex = mkOption {
      type = types.attrsOf types.int;
      readOnly = true;
      description = "Layer name to number, for settings that take a layer number.";
    };
  };

  config = {
    id = render.layoutId config;
    layerIndex = lib.listToAttrs (
      lib.imap0 (index: layer: lib.nameValuePair layer.name index) config.layers
    );
    defines.SERIAL_NUMBER = lib.mkDefault ''"keynix/${config.id}"'';
  };
}
