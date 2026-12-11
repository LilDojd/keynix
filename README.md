# keynix

Keyboards declared in Nix. Layers are text grids; keynix builds the firmware and flashes it.

QMK only, flashed with ZSA's `zapp`.

## Usage

```nix
{ inputs, ... }:
{
  imports = [ inputs.keynix.flakeModules.default ];

  perSystem.keynix.qmk.keyboards.voyager = {
    source = inputs.keynix.sources.zsa;
    keyboard = "zsa/wireless_voyager";
    layout = "LAYOUT_voyager";

    aliases.GUI_A = "MT(MOD_LGUI, KC_A)";
    defines.TAPPING_TERM = 150;
    rules.LAYER_LOCK_ENABLE = true;

    layers = [
      {
        name = "base";
        keys = ''
          KC_ESC Q W E R T ...
        '';
      }
    ];
  };
}
```

```sh
nix build .#voyager         # firmware
nix run   .#voyager.flash   # flash it
nix build .#voyager.keymap  # generated keymap.c, config.h, rules.mk
```

See `examples/voyager` for a full keyboard.

## Layer grids

- Keys are whitespace-separated, in the order the layout macro takes them. `#` starts a comment.
- A key is an alias or a QMK keycode without spaces.
- Letters, digits, `F1`-`F24`, `___` (transparent) and `xxx` (no key) need no `KC_` prefix.
- Layers are referenced in upper case: `MO(LOW)`.
- A layer with the wrong number of keys fails evaluation.
