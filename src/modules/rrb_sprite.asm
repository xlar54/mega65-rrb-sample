; ------------------------------------------------------------
; RRB Soft-Sprite Renderer
; ------------------------------------------------------------
;
; A screen row is split into two regions:
;   cells 0..19  : stable NCM patterned background
;   cells 20..24 : RRB overlay area used by the moving sprite
;
; To erase the sprite, repaint its two old background rows. To draw the sprite,
; place a transparent GOTOX at sprite_x, draw two FCM tiles, then terminate the
; line with an offscreen GOTOX + dummy blank tile.
; ------------------------------------------------------------

erase_softsprite:
        lda sprite_yrow
        jsr restore_background_row

        lda sprite_yrow
        clc
        adc #1
        jsr restore_background_row
        rts

draw_softsprite:
        lda #<TILE0
        sta tile_left
        lda #<TILE1
        sta tile_right
        lda sprite_yrow
        jsr draw_sprite_row

        lda #<TILE2
        sta tile_left
        lda #<TILE3
        sta tile_right
        lda sprite_yrow
        clc
        adc #1
        jsr draw_sprite_row
        rts

draw_sprite_row:
        jsr set_row_ptrs

        ; Overlay cell 0: GOTOX sprite_x, transparent overlay enabled.
        ldy #OVERLAY_OFFSET
        lda sprite_x_lo
        sta (scrptr),y

        iny
        lda sprite_x_hi
        and #$03
        sta (scrptr),y

        ldy #OVERLAY_OFFSET
        lda #GOTOX_TRANS
        sta (colptr),y

        iny
        lda #0
        sta (colptr),y

        ; Overlay cell 1: left FCM tile.
        ldy #OVERLAY_OFFSET+2
        lda tile_left
        sta (scrptr),y

        iny
        lda #0
        sta (scrptr),y

        ldy #OVERLAY_OFFSET+2
        lda #0
        sta (colptr),y

        iny
        lda #FCM_FALLBACK_COLOUR
        sta (colptr),y

        ; Overlay cell 2: right FCM tile.
        ldy #OVERLAY_OFFSET+4
        lda tile_right
        sta (scrptr),y

        iny
        lda #0
        sta (scrptr),y

        ldy #OVERLAY_OFFSET+4
        lda #0
        sta (colptr),y

        iny
        lda #FCM_FALLBACK_COLOUR
        sta (colptr),y

        ; Overlay cell 3: move to the right edge.
        ldy #OVERLAY_OFFSET+6
        lda #<RIGHT_EDGE
        sta (scrptr),y

        iny
        lda #>RIGHT_EDGE
        and #$03
        sta (scrptr),y

        ldy #OVERLAY_OFFSET+6
        lda #GOTOX
        sta (colptr),y

        iny
        lda #0
        sta (colptr),y

        ; Overlay cell 4: dummy blank tile after the offscreen GOTOX.
        ldy #OVERLAY_OFFSET+8
        lda #<TILE_BLANK
        sta (scrptr),y

        iny
        lda #>TILE_BLANK
        sta (scrptr),y

        ldy #OVERLAY_OFFSET+8
        lda #0
        sta (colptr),y

        iny
        sta (colptr),y
        rts

restore_background_row:
        sta bg_row_seed
        jsr set_row_ptrs

        ; Stable pseudo-random-ish pattern: row seed chooses the first glyph,
        ; then each column advances by three through the eight glyph tiles.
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
