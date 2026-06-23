MEGA65 RRB Bouncing Balls Sample
================================

A compact MEGA65 sample that demonstrates the VIC-IV **Raster Rewrite Buffer
(RRB)** with 20 autonomous 16x16 soft sprites bouncing around the screen. The
balls are built from four 8x8 Full Colour Mode (FCM) tiles and positioned with
RRB `GOTOX` commands rather than hardware sprites.

How it works
------------

The screen is configured as a 40-column SEAM (Screen Extended Attribute Mode)
display backed by FCM/NCM tiles:

- Screen RAM at `$4000`, colour RAM via the visible `$D800` window.
- Each logical cell is 2 screen bytes + 2 colour bytes. Each row uses 40 cells
  / 80 bytes: 20 wide NCM background glyph cells, then 20 RRB/FCM overlay cells.
  CHR16 + FCLRLO + FCLRHI are enabled via `VIC_D054`.
- The four ball tiles are FCM character data at `$3000` (`TILE0..TILE3`);
  `TILE_BLANK` at `$3100` is used for offscreen dummy cells, and
  `TILE_BG0..TILE_BG7` provide the patterned background glyphs.

Every frame the program restores all rows to the NCM patterned background,
updates the parallel ball state tables, and appends each visible ball row into
that row's RRB overlay area.

Each ball row uses three overlay cells:

1. `GOTOX ball_x` with the transparent-overlay flag, so the row restarts at the
   ball's pixel X.
2. left FCM tile.
3. right FCM tile.

After the last overlay item, the row is terminated with `GOTOX RIGHT_EDGE` plus
a blank dummy tile. The 2KB visible colour-RAM window limits each row to 80
bytes, so a row can hold six ball rows plus the terminator. If more than six
ball rows land on the same character row in one frame, the extras are skipped
for that frame instead of writing past the row.

Code layout
-----------

`src/main.asm` is the entry point and high-level program loop. The reusable code
lives in `src/modules`:

- `config.asm` - memory layout, tile numbers, row geometry, register aliases,
  ball bounds, and zero-page pointers.
- `bootstrap.asm` - BASIC loader stub (`BANK 0`, then `SYS 8224`).
- `platform.asm` - VIC-IV register unlock and save/restore of the VIC state
  touched by the demo.
- `video.asm` - SEAM/RRB screen setup, screen/colour RAM clearing, row
  initialisation, and frame wait.
- `movement.asm` - autonomous ball movement and edge bounce logic.
- `rrb_sprite.asm` - row background restoration and multi-ball RRB overlay
  writing.
- `state.asm` - runtime variables, ball tables, overlay cursors, and the
  `row * ROW_BYTES` lookup tables.
- `tiles.asm` - FCM ball tiles and NCM background glyph tiles.

For reuse, start with `config.asm`, `video.asm`, and `rrb_sprite.asm`. The row
layout contract is: background cells first, overlay cells after
`OVERLAY_OFFSET`, and every frame must restore a row before appending new RRB
overlay cells to it.

Controls
--------

There are no joystick controls on this branch. The balls move on their own.
Reset/stop the emulator to exit, or call `exit_program` from a monitor if you
need the VIC state restored first.

Build
-----

Run `build.bat` from this directory. It assembles `src/main.asm` with the
bundled `64tass.exe`, writes `target/rrballs.prg`, and packs it into a bootable
`target/rrballs.d81` with `c1541.exe`.

Run
---

Run `run.bat` to build and launch the D81 in Xemu (expects
`C:\Emulation\Mega65\xmega65.exe`; edit the path in `run.bat` if yours differs).

To run by hand on a real MEGA65 or in Xemu:

    DLOAD "RRBALLS"
    RUN

Notes
-----

This targets the 45GS02. On this CPU `STZ` stores the **Z register**, not zero,
so the code uses `LDA #0 / STA` wherever a zero store is needed.
