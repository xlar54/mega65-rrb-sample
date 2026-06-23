; ------------------------------------------------------------
; Soft-Sprite Movement
; ------------------------------------------------------------
;
; Horizontal movement is pixel based, because RRB GOTOX can place a row at an
; arbitrary pixel X. Vertical movement is row based to keep the sample compact:
; one step = one 8-pixel character row.
; ------------------------------------------------------------

apply_joystick:
        lda joy_state
        and #JOY_LEFT
        bne no_left
        jsr move_left
no_left:

        lda joy_state
        and #JOY_RIGHT
        bne no_right
        jsr move_right
no_right:

        lda joy_state
        and #JOY_UP
        bne no_up
        jsr move_up
no_up:

        lda joy_state
        and #JOY_DOWN
        bne no_down
        jsr move_down
no_down:
        rts

move_left:
        lda sprite_x_hi
        bne do_sub_x

        lda sprite_x_lo
        cmp #2
        bcs do_sub_x

        lda #0
        sta sprite_x_lo
        sta sprite_x_hi
        rts

do_sub_x:
        sec
        lda sprite_x_lo
        sbc #2
        sta sprite_x_lo
        lda sprite_x_hi
        sbc #0
        sta sprite_x_hi
        rts

move_right:
        clc
        lda sprite_x_lo
        adc #2
        sta sprite_x_lo
        lda sprite_x_hi
        adc #0
        sta sprite_x_hi

        lda sprite_x_hi
        cmp #>MAX_X
        bcc right_ok
        bne clamp_right

        lda sprite_x_lo
        cmp #<(MAX_X + 1)       ; allow positions through MAX_X
        bcc right_ok

clamp_right:
        lda #<MAX_X
        sta sprite_x_lo
        lda #>MAX_X
        sta sprite_x_hi

right_ok:
        rts

move_up:
        lda sprite_yrow
        beq up_done
        dec sprite_yrow
up_done:
        rts

move_down:
        lda sprite_yrow
        cmp #MAX_YROW
        bcs down_done
        inc sprite_yrow
down_done:
        rts
