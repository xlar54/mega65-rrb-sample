; ------------------------------------------------------------
; RRB Multi-Ball Renderer
; ------------------------------------------------------------
;
; Row layout:
;   cells 0..19  : stable NCM patterned background
;   cells 20..39 : RRB overlay cells
;
; Every frame, all rows are restored to background + an end-of-line marker.
; Each ball row then appends:
;   GOTOX ball_x, left FCM tile, right FCM tile
; and rewrites the row's end-of-line marker after the new last tile.
;
; With a 2KB visible colour-RAM window, ROW_BYTES must stay <= 80. That gives
; room for six ball rows on any one character row: 6 * 3 overlay cells, plus
; 2 cells for EOL. Extra balls on an overcrowded row are skipped for that frame.
; ------------------------------------------------------------

restore_all_rows:
        ldx #0
restore_all_rows_loop:
        txa
        pha
        jsr restore_background_row
        pla
        tax

        inx
        cpx #DISPLAY_ROWS
        bne restore_all_rows_loop
        rts

draw_balls:
        ldx #0

draw_balls_loop:
        stx ball_index

        lda ball_x_lo,x
        sta current_x_lo
        lda ball_x_hi,x
        sta current_x_hi

        lda #<TILE0
        sta tile_left
        lda #<TILE1
        sta tile_right
        lda ball_yrow,x
        jsr draw_ball_row

        ldx ball_index
        lda #<TILE2
        sta tile_left
        lda #<TILE3
        sta tile_right
        lda ball_yrow,x
        clc
        adc #1
        jsr draw_ball_row

        ldx ball_index
        inx
        cpx #NUM_BALLS
        bne draw_balls_loop
        rts

draw_ball_row:
        sta current_row
        jsr set_row_ptrs

        ldx current_row
        lda row_overlay_next,x
        cmp #MAX_BALL_ROW_OFFSET + 1
        bcs draw_ball_row_done
        tay

        ; Ball cell 0: transparent GOTOX to the ball's pixel X.
        lda current_x_lo
        sta (scrptr),y

        iny
        lda current_x_hi
        and #$03
        sta (scrptr),y

        dey
        lda #GOTOX_TRANS
        sta (colptr),y

        iny
        lda #0
        sta (colptr),y

        ; Ball cell 1: left FCM tile.
        iny
        lda tile_left
        sta (scrptr),y
        lda #0
        sta (colptr),y

        iny
        lda #0
        sta (scrptr),y
        lda #FCM_FALLBACK_COLOUR
        sta (colptr),y

        ; Ball cell 2: right FCM tile.
        iny
        lda tile_right
        sta (scrptr),y
        lda #0
        sta (colptr),y

        iny
        lda #0
        sta (scrptr),y
        lda #FCM_FALLBACK_COLOUR
        sta (colptr),y

        ; Y now points at the second byte of the right tile. Advance once to
        ; the next free overlay byte and store that offset for the row.
        iny
        tya
        ldx current_row
        sta row_overlay_next,x
        tay
        jsr write_row_eol_at_y

draw_ball_row_done:
        rts

restore_background_row:
        sta bg_row_seed
        jsr set_row_ptrs

        lda bg_row_seed
        asl
        clc
        adc bg_row_seed
        and #$07
        sta bg_tile_index

        ldy #0
        ldx #BASE_CELLS

restore_background_loop:
        lda bg_tile_index
        clc
        adc #<TILE_BG0
        sta (scrptr),y
        lda #NCM
        sta (colptr),y

        iny
        lda #>TILE_BG0
        sta (scrptr),y
        lda #0
        sta (colptr),y

        iny
        lda bg_tile_index
        clc
        adc #3
        and #$07
        sta bg_tile_index
        dex
        bne restore_background_loop

        ldx #OVERLAY_CELLS

clear_overlay_loop:
        lda #<TILE_BLANK
        sta (scrptr),y
        lda #0
        sta (colptr),y

        iny
        lda #>TILE_BLANK
        sta (scrptr),y
        lda #0
        sta (colptr),y

        iny
        dex
        bne clear_overlay_loop

        ldx bg_row_seed
        lda #OVERLAY_OFFSET
        sta row_overlay_next,x
        ldy #OVERLAY_OFFSET
        jsr write_row_eol_at_y
        rts

write_row_eol_at_y:
        lda #<RIGHT_EDGE
        sta (scrptr),y
        lda #GOTOX
        sta (colptr),y

        iny
        lda #>RIGHT_EDGE
        and #$03
        sta (scrptr),y
        lda #0
        sta (colptr),y

        iny
        lda #<TILE_BLANK
        sta (scrptr),y
        lda #0
        sta (colptr),y

        iny
        lda #>TILE_BLANK
        sta (scrptr),y
        lda #0
        sta (colptr),y
        rts

set_row_ptrs:
        tay

        lda row_offset_lo,y
        sta scrptr
        sta colptr

        lda row_offset_hi,y
        clc
        adc #>SCREEN_BASE
        sta scrptr+1

        lda row_offset_hi,y
        clc
        adc #>COLOR_BASE
        sta colptr+1
        rts
