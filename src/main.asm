; ------------------------------------------------------------
; MEGA65 RRB soft-sprite sample
; ------------------------------------------------------------
;
; This file is intentionally small: it owns the program lifecycle and pulls in
; reusable modules for platform setup, video/RRB configuration, input, movement,
; sprite rendering, runtime state, and tile assets.
;
; Build with:
;   build.bat
;
; Run on MEGA65 / Xemu:
;   DLOAD "RRBJOY"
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
        jsr init_joystick
        jsr setup_rrb_screen
        jsr init_screen
        jsr draw_softsprite

main_loop:
        jsr wait_frame

        jsr read_joystick
        sta joy_state

        lda joy_state
        and #JOY_FIRE
        beq exit_program

        jsr erase_softsprite
        jsr apply_joystick
        jsr draw_softsprite

        jmp main_loop

exit_program:
        jsr erase_softsprite
        jsr restore_vic_state
        cli
        jsr CINT
        rts

; ------------------------------------------------------------
; Modules
; ------------------------------------------------------------

.include "modules/platform.asm"
.include "modules/video.asm"
.include "modules/input.asm"
.include "modules/movement.asm"
.include "modules/rrb_sprite.asm"
.include "modules/state.asm"
.include "modules/tiles.asm"
