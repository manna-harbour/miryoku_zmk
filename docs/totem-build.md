# Totem build instructions

This document describes how to build the Miryoku ZMK firmware for the **Totem**
keyboard from the `totem_customizations` branch.

## Branch overview

| Branch | Purpose |
|---|---|
| `master` | Clean upstream Miryoku ZMK |
| `corne_customizations` | Corne-specific customizations |
| `totem_customizations` | Totem build: GACS Base, CAGS Extra, free outer keys |

The Totem branch changes:

- **Base layer**: standard Colemak-DH with **GACS** home-row mods
  (GUI, Alt, Ctrl, Shift from pinky to index).
- **Extra layer**: Colemak-DH with **CAGS** home-row mods
  (Ctrl, Alt, GUI, Shift from pinky to index).
- **Outer keys**: the Totem's two extra outer keys are wired as `K38` (left)
  and `K39` (right). They are currently `U_NU` (`&none`) on Base and Extra,
  ready to be assigned later.

## GitHub Actions build (recommended)

1. Open your fork on GitHub and go to **Actions**.
2. Select the **Build Inputs** workflow.
3. Click **Run workflow**.
4. Fill in the form:

   | Field | Value |
   |---|---|
   | **Branch** | `totem_customizations` |
   | **board** | `seeeduino_xiao_ble` |
   | **shield** | `totem_left,totem_right` |
   | **alphas** | `default` |
   | **nav** | `default` |
   | **layers** | `default` |
   | **mapping** | `default` |
   | **custom_config** | `default` |
   | **kconfig** | `default` |
   | **branches** | `default` |
   | **modules** | `default` |

5. Click **Run workflow**.

6. When the build finishes, download the artifacts. They will be named
   approximately:

   ```text
   miryoku_zmk-totem_left-seeeduino_xiao_ble
   miryoku_zmk-totem_right-seeeduino_xiao_ble
   ```

   Each artifact contains a `zmk.uf2` file.

7. Flash each half:

   - Connect the **left** half via USB-C.
   - Double-tap the reset button so the XIAO BLE bootloader drive appears.
   - Drag the `zmk.uf2` from the **left** artifact onto the drive.
   - Repeat with the **right** half and the **right** artifact.

> Leave `alphas` and `extra` at `default`. The Totem branch defines Base and
> Extra directly in `miryoku/custom_config.h`, so those workflow options are
> overridden by the branch configuration.

## Local build (optional)

Set up the ZMK build environment first:

- https://zmk.dev/docs/development/setup

The Totem shield is out-of-tree. The GitHub workflow clones it automatically;
for a local build, clone and symlink it manually:

```bash
git clone https://github.com/GEIGEIGEIST/zmk-config-totem.git /tmp/zmk-config-totem

mkdir -p /home/rap/code/miryoku_zmk/config/boards/shields
ln -sfn /tmp/zmk-config-totem/config/boards/shields/totem \
        /home/rap/code/miryoku_zmk/config/boards/shields/totem
```

From your ZMK workspace's `zmk/app` directory, build each side separately:

```bash
west build -b seeeduino_xiao_ble -d build/totem_left -- \
  -DSHIELD=totem_left \
  -DZMK_CONFIG=/home/rap/code/miryoku_zmk/config

west build -b seeeduino_xiao_ble -d build/totem_right -- \
  -DSHIELD=totem_right \
  -DZMK_CONFIG=/home/rap/code/miryoku_zmk/config
```

The firmware files will be at:

```text
build/totem_left/zephyr/zmk.uf2
build/totem_right/zephyr/zmk.uf2
```

Flash `totem_left/zephyr/zmk.uf2` to the left half and
`totem_right/zephyr/zmk.uf2` to the right half.

## Using the two extra outer keys later

The Totem's extra outer keys are the first and last entries of the bottom row
of each layer macro in `miryoku/custom_config.h`.

In `MIRYOKU_LAYER_BASE` and `MIRYOKU_LAYER_EXTRA`, they currently look like:

```c
U_NU,              U_NP,              U_LT(U_MEDIA, ESC), ...
...
... U_LT(U_FUN, DEL),  U_NP,              U_NU
```

`U_NU` means "available but unused". To assign a binding, replace the first or
last `U_NU` with a key or behavior, for example:

```c
&kp A,             U_NP,              U_LT(U_MEDIA, ESC), ...
...
... U_LT(U_FUN, DEL),  U_NP,              &kp B
```

Other layers (Nav, Mouse, Media, Num, Sym, Fun, Tap, Button) still use the
upstream defaults, where those outer positions are `U_NP` (`&none`). To use the
outer keys on one of those layers, define that layer's macro in
`miryoku/custom_config.h` and replace the first/last `U_NP` with your binding.

The mapping that exposes the keys is in `miryoku/mapping/38/totem.h`:

```c
K38  K20  K21  K22  K23  K24       K25  K26  K27  K28  K29  K39
```

## Notes

- Board: `seeeduino_xiao_ble`
- Shields: `totem_left`, `totem_right`
- The Totem branch uses the current Miryoku/ZMK hold-tap helpers
  (`U_MT`, `U_LT`) rather than the old `&hm`/`&lt` syntax, so it builds
  against current ZMK.
- If the workflow reports that the shield is not found, confirm that the
  **board** is `seeeduino_xiao_ble` and that the out-of-tree Totem shield is
  available through `.github/workflows/outboards/shields/totem`.
