{ lib }:
let
  inherit (lib)
    concatMapStrings
    concatMapStringsSep
    concatStringsSep
    filter
    imap0
    isBool
    isInt
    mapAttrsToList
    optionalString
    ;

  builtinAliases =
    lib.genAttrs (lib.stringToCharacters "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789") (c: "KC_${c}")
    // lib.genAttrs' (lib.range 1 24) (n: lib.nameValuePair "F${toString n}" "KC_F${toString n}")
    // {
      "___" = "KC_TRNS";
      "xxx" = "KC_NO";
    };

  words = line: filter (word: word != "") (lib.splitString " " line);
  withoutComment = line: builtins.head (lib.splitString "#" line);
  spacesOnly = builtins.replaceStrings [ "\t" ] [ " " ];

  value = v: if isInt v then toString v else v;
  yesNo = v: if v then "yes" else "no";
  rows = concatMapStringsSep ",\n" (row: "    " + concatStringsSep ", " row);
in
rec {
  parseGrid =
    grid:
    filter (row: row != [ ]) (
      map (line: words (spacesOnly (withoutComment line))) (lib.splitString "\n" grid)
    );

  keyCount = grid: builtins.length (lib.flatten (parseGrid grid));

  resolveGrid =
    aliases: grid:
    let
      table = builtinAliases // aliases;
    in
    map (map (token: table.${token} or token)) (parseGrid grid);

  layerId = lib.toUpper;

  layoutId =
    { layers, aliases, ... }:
    builtins.substring 0 12 (
      builtins.hashString "sha256" (builtins.toJSON (map (layer: resolveGrid aliases layer.keys) layers))
    );

  keymapC =
    {
      layout,
      layers,
      aliases,
      customKeycodes,
      chordalHoldLayout,
      extraC,
      ...
    }:
    ''
      #include QMK_KEYBOARD_H

      enum layers { ${concatMapStringsSep ", " (layer: layerId layer.name) layers} };
    ''
    + optionalString (customKeycodes != [ ]) ''

      enum custom_keycodes { ${builtins.head customKeycodes} = SAFE_RANGE${
        concatMapStrings (keycode: ", ${keycode}") (builtins.tail customKeycodes)
      } };
    ''
    + ''

      const uint16_t PROGMEM keymaps[][MATRIX_ROWS][MATRIX_COLS] = {
      ${concatMapStringsSep "\n" (layer: ''
        [${layerId layer.name}] = ${layout}(
        ${rows (resolveGrid aliases layer.keys)}
        ),'') layers}
      };
    ''
    + optionalString (chordalHoldLayout != null) ''

      const char chordal_hold_layout[MATRIX_ROWS][MATRIX_COLS] PROGMEM = ${layout}(
      ${rows (map (map (hand: "'${hand}'")) (parseGrid chordalHoldLayout))}
      );
    ''
    + optionalString (extraC != "") "\n${extraC}";

  configH =
    defines:
    "#pragma once\n"
    + concatStringsSep "" (
      mapAttrsToList (
        name: v:
        "#undef ${name}\n"
        + optionalString (v != false) "#define ${name}${optionalString (!isBool v) " ${value v}"}\n"
      ) defines
    );

  rulesMk =
    rules:
    concatStringsSep "" (
      mapAttrsToList (name: v: "${name} = ${if isBool v then yesNo v else value v}\n") rules
    );
}
