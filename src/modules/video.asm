; ------------------------------------------------------------
; Video / Screen Setup
; ------------------------------------------------------------
;
; The sample uses 40-column SEAM rows:
;   screen byte 0
;   screen byte 1
;   colour byte 0
;   colour byte 1
;
; Each row has 20 NCM background glyph cells followed by 5 RRB overlay cells.
; ------------------------------------------------------------

setup_rrb_screen:
        ; Avoid VIC-II hot-register propagation while programming VIC-IV state.
        lda #$80
        trb VIC_D05D

        ; Clear fine X scroll so RRB pixel positions line up with x=0.
        lda #$07
        trb VIC_D016

        ; Screen RAM at SCREEN_BASE.
        lda #<SCREEN_BASE
        sta SCRNPTR0
        lda #>SCREEN_BASE
        sta SCRNPTR1
        lda #0
        sta SCRNPTR2
        sta SCRNPTR3

        ; Colour RAM offset 0, visible through the $D800-$DFFF CPU window.
        sta COLPTR0
        sta COLPTR1

        ; CRAM2K: map 2KB colour RAM over $D800-$DFFF for CPU writes.
        lda VIC_D030
        ora #$01
        sta VIC_D030

        ; H320/40-column mode and full 8-bit colour byte 1.
        lda VIC_D031
        and #%01011111          ; clear H640 and ATTR
        sta VIC_D031

        lda #ROW_BYTES
        sta VIC_D058
        lda #0
        sta VIC_D059

        lda #DISPLAY_CHARS
        sta CHRCOUNT
        lda SCRNPTR3
        and #$cf                ; CHRCOUNT high bits live in D063 bits 4-5
        sta SCRNPTR3
        lda #DISPLAY_ROWS
        sta DISPROWS

        lda #<TEXT_ORIGIN_X
        sta TEXTXPOS0
        lda #>TEXT_ORIGIN_X
        sta TEXTXPOS1
        lda #<TEXT_ORIGIN_Y
        sta TEXTYPOS0
        lda #>TEXT_ORIGIN_Y
        sta TEXTYPOS1

        ; CHR16 + FCLRLO + FCLRHI. FCLRLO is required because these tile
        ; numbers are below $0100.
        lda VIC_D054
        and #%11110000
        ora #%00000111
        sta VIC_D054

        lda #0
        sta BORDER
        sta BGCOLOUR
        rts

init_screen:
        lda #0
        ldx #0

clear_loop:
        sta SCREEN_BASE+$000,x
        sta SCREEN_BASE+$100,x
        sta SCREEN_BASE+$200,x
        sta SCREEN_BASE+$300,x
        sta SCREEN_BASE+$400,x
        sta SCREEN_BASE+$500,x
        sta SCREEN_BASE+$600,x
        sta SCREEN_BASE+$700,x

        sta COLOR_BASE+$000,x
        sta COLOR_BASE+$100,x
        sta COLOR_BASE+$200,x
        sta COLOR_BASE+$300,x
        sta COLOR_BASE+$400,x
        sta COLOR_BASE+$500,x
        sta COLOR_BASE+$600,x
        sta COLOR_BASE+$700,x

        inx
        bne clear_loop

        ldx #0

init_rows_loop:
        txa
        pha
        jsr restore_background_row
        pla
        tax

        inx
        cpx #DISPLAY_ROWS
        bne init_rows_loop
        rts

wait_frame:
        lda #250
wf1:
        cmp RASTER
        bne wf1
wf2:
        cmp RASTER
        beq wf2
        rts
