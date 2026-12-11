{ lib }:
let
  render = import ../qmk/render.nix { inherit lib; };
in
{
  testParseGridSkipsCommentsAndBlankLines = {
    expr = render.parseGrid ''
      # top row
      Q  W   # trailing comment

          KC_SPC
    '';
    expected = [
      [
        "Q"
        "W"
      ]
      [ "KC_SPC" ]
    ];
  };

  testResolveGridAppliesBuiltinAndUserAliases = {
    expr = render.resolveGrid { GUI_A = "MT(MOD_LGUI, KC_A)"; } "GUI_A 1 F5 ___ xxx MO(LOW)";
    expected = [
      [
        "MT(MOD_LGUI, KC_A)"
        "KC_1"
        "KC_F5"
        "KC_TRNS"
        "KC_NO"
        "MO(LOW)"
      ]
    ];
  };

  testLayoutIdIgnoresHowKeysAreSpelled = {
    expr =
      render.layoutId {
        aliases.SPC = "KC_SPC";
        layers = [ { keys = "A   SPC"; } ];
      } == render.layoutId {
        aliases = { };
        layers = [ { keys = "KC_A KC_SPC"; } ];
      };
    expected = true;
  };

  testConfigHRendersEachKindOfValue = {
    expr = render.configH {
      CHORDAL_HOLD = true;
      NKRO = false;
      TAPPING_TERM = 150;
    };
    expected = ''
      #pragma once
      #undef CHORDAL_HOLD
      #define CHORDAL_HOLD
      #undef NKRO
      #undef TAPPING_TERM
      #define TAPPING_TERM 150
    '';
  };

  testRulesMkRendersBooleansAsYesNo = {
    expr = render.rulesMk {
      CONSOLE_ENABLE = false;
      DRIVER = "navigator_trackpad";
    };
    expected = ''
      CONSOLE_ENABLE = no
      DRIVER = navigator_trackpad
    '';
  };
}
