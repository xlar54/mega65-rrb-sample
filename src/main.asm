; ------------------------------------------------------------
; MEGA65 RRB bouncing-balls sample
; ------------------------------------------------------------
;
; This file is intentionally small: it owns the program lifecycle and pulls in
; reusable modules for platform setup, video/RRB configuration, ball movement,
; soft-sprite rendering, runtime state, and tile assets.
;
; Build with:
;   build.bat
;
; Run on MEGA65 / Xemu:
;   DLOAD "RRBALLS"
;   RUN
; ------------------------------------------------------------

.cpu "45gs02"

.include "modules/config.asm"
.include "modules/bootstrap.asm"

; ------------------------------------------------------------
; Program Entry
; ------------------------------------------------------------

* = CODE_START

start:
        sei

        jsr enable_viciv
        jsr save_vic_state
        jsr setup_rrb_screen
        jsr init_screen
        jsr draw_balls

main_loop:
        jsr wait_frame

        jsr restore_all_rows
        jsr update_balls
        jsr draw_balls

        jmp main_loop

exit_program:
        jsr restore_all_rows
        jsr restore_vic_state
        cli
        jsr CINT
        rts

; ------------------------------------------------------------
; Modules
; ------------------------------------------------------------

.include "modules/platform.asm"
.include "modules/video.asm"
.include "modules/movement.asm"
.include "modules/rrb_sprite.asm"
.include "modules/state.asm"
.include "modules/tiles.asm"
