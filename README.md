MEGA65 RRB Sample
=================

A minimal MEGA65 sample that demonstrates the VIC-IV **Raster Rewrite Buffer
(RRB)**. It draws a 16x16 "soft sprite" built from four 8x8 Full Colour Mode
(FCM) tiles and moves it around with a joystick in control port 2. The sprite is
positioned purely through RRB `GOTOX` commands rather than hardware sprites.

How it works
------------

The screen is configured as a 40-column SEAM (Screen Extended Attribute Mode)
display backed by FCM/NCM tiles:

- Screen RAM at `$4000`, colour RAM via the visible `$D800` window.
- Each logical cell is 2 screen bytes + 2 colour bytes. Each row uses 25 cells
  / 50 bytes: 20 wide NCM background glyph cells, then 5 RRB/FCM overlay cells.
  CHR16 + FCLRLO + FCLRHI are enabled via `VIC_D054`.
- The four sprite tiles are FCM character data at `$3000` (`TILE0..TILE3`);
  `TILE_BLANK` at `$3100` is used for offscreen dummy cells, and
  `TILE_BG0..TILE_BG7` provide the patterned background glyphs.

Each soft-sprite row uses the five overlay cells after the background:

1. `GOTOX sprite_x` with the transparent-overlay flag, so the row restarts at the
   sprite's pixel X.
2. left FCM tile
3. right FCM tile
4. `GOTOX RIGHT_EDGE`
5. a blank offscreen dummy tile to terminate the row cleanly.

Rows the sprite does not occupy are blanked by repainting the row background.

Code layout
-----------

`src/main.asm` is the entry point and high-level program loop. The reusable code
lives in `src/modules`:

- `config.asm` - memory layout, tile numbers, row geometry, register aliases,
  joystick bits, and zero-page pointers.
- `bootstrap.asm` - BASIC loader stub (`BANK 0`, then `SYS 8224`).
- `platform.asm` - VIC-IV register unlock and save/restore of the VIC state
  touched by the demo.
- `video.asm` - SEAM/RRB screen setup, screen/colour RAM clearing, row
  initialisation, and frame wait.
- `input.asm` - joystick setup/read. It documents the CRAM2K `$DC00` caveat and
  temporarily exposes normal I/O when reading CIA1.
- `movement.asm` - joystick-to-position logic and bounds checks.
- `rrb_sprite.asm` - row background restoration, RRB overlay cell writing, and
  soft-sprite draw/erase.
- `state.asm` - runtime variables and the `row * ROW_BYTES` lookup tables.
- `tiles.asm` - FCM sprite tiles and NCM background glyph tiles.

For reuse, start with `config.asm`, `video.asm`, and `rrb_sprite.asm`. The row
layout contract is: background cells first, overlay cells after
`OVERLAY_OFFSET`, and every erase must restore the affected background rows.

Controls (joystick, control port 2)
-----------------------------------

- **Left / Right** - move the sprite horizontally, 2 pixels per frame, pixel-
  positioned via RRB `GOTOX`.
- **Up / Down** - move the sprite vertically by a character row (8 pixels) per
  step.
- **Fire** - exit, restore the previous VIC state, and return to BASIC.

Build
-----

Run `build.bat` from this directory. It assembles `src/main.asm` with the bundled
`64tass.exe`, writes `target/rrbjoy.prg`, and packs it into a bootable
`target/rrbjoy.d81` with `c1541.exe`.

Run
---

Run `run.bat` to build and launch the D81 in Xemu (expects
`C:\Emulation\Mega65\xmega65.exe`; edit the path in `run.bat` if yours differs).

To run by hand on a real MEGA65 or in Xemu:

    DLOAD "RRBJOY"
    RUN

Notes
-----

This targets the 45GS02. On this CPU `STZ` stores the **Z register**, not zero,
so the code uses `LDA #0 / STA` wherever a zero store is needed.
