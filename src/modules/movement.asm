; ------------------------------------------------------------
; Ball Movement
; ------------------------------------------------------------
;
; Balls move horizontally every frame in pixel units. Vertical movement is row
; based (8 pixels per step) to match the simple two-row soft-sprite renderer.
; The vertical update runs every fourth frame so the balls read as bouncing
; rather than jittering.
; ------------------------------------------------------------

update_balls:
        inc frame_count

        ldx #0
update_x_loop:
        stx ball_index
        jsr update_ball_x
        ldx ball_index
        inx
        cpx #NUM_BALLS
        bne update_x_loop

        lda frame_count
        and #$03
        bne update_done

        ldx #0
update_y_loop:
        stx ball_index
        jsr update_ball_y
        ldx ball_index
        inx
        cpx #NUM_BALLS
        bne update_y_loop

update_done:
        rts

update_ball_x:
        lda ball_dx,x
        bmi move_ball_left

move_ball_right:
        sta move_amount
        clc
        lda ball_x_lo,x
        adc move_amount
        sta ball_x_lo,x
        lda ball_x_hi,x
        adc #0
        sta ball_x_hi,x

        lda ball_x_hi,x
        cmp #>MAX_X
        bcc ball_x_done
        bne bounce_right_edge

        lda ball_x_lo,x
        cmp #<(MAX_X + 1)
        bcc ball_x_done

bounce_right_edge:
        lda #<MAX_X
        sta ball_x_lo,x
        lda #>MAX_X
        sta ball_x_hi,x
        lda ball_dx,x
        jsr negate_a
        sta ball_dx,x
        rts

move_ball_left:
        jsr negate_a
        sta move_amount

        lda ball_x_hi,x
        bne subtract_ball_x

        lda ball_x_lo,x
        cmp move_amount
        bcs subtract_ball_x

        lda #0
        sta ball_x_lo,x
        sta ball_x_hi,x
        lda move_amount
        sta ball_dx,x
        rts

subtract_ball_x:
        sec
        lda ball_x_lo,x
        sbc move_amount
        sta ball_x_lo,x
        lda ball_x_hi,x
        sbc #0
        sta ball_x_hi,x

ball_x_done:
        rts

update_ball_y:
        lda ball_dy,x
        bmi move_ball_up

move_ball_down:
        lda ball_yrow,x
        cmp #MAX_YROW
        bcc do_move_ball_down

        lda #$ff
        sta ball_dy,x
        dec ball_yrow,x
        rts

do_move_ball_down:
        inc ball_yrow,x
        rts

move_ball_up:
        lda ball_yrow,x
        bne do_move_ball_up

        lda #1
        sta ball_dy,x
        inc ball_yrow,x
        rts

do_move_ball_up:
        dec ball_yrow,x
        rts

negate_a:
        eor #$ff
        clc
        adc #1
        rts
