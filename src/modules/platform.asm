; ------------------------------------------------------------
; Platform / VIC State
; ------------------------------------------------------------
;
; These routines make VIC-IV registers visible and preserve enough state to
; return to BASIC cleanly when fire is pressed.
; ------------------------------------------------------------

enable_viciv:
        lda #$47
        sta VIC_KEY
        lda #$53
        sta VIC_KEY
        rts

save_vic_state:
        lda VIC_D016
        sta old_d016
        lda VIC_D030
        sta old_d030
        lda VIC_D031
        sta old_d031
        lda TEXTXPOS0
        sta old_textx0
        lda TEXTXPOS1
        sta old_textx1
        lda TEXTYPOS0
        sta old_texty0
        lda TEXTYPOS1
        sta old_texty1
        lda VIC_D054
        sta old_d054
        lda VIC_D05D
        sta old_d05d
        lda CHRCOUNT
        sta old_chr_count
        lda VIC_D058
        sta old_d058
        lda VIC_D059
        sta old_d059
        lda DISPROWS
        sta old_disp_rows

        lda SCRNPTR0
        sta old_scrn0
        lda SCRNPTR1
        sta old_scrn1
        lda SCRNPTR2
        sta old_scrn2
        lda SCRNPTR3
        sta old_scrn3

        lda COLPTR0
        sta old_col0
        lda COLPTR1
        sta old_col1
        rts

restore_vic_state:
        lda old_d054
        sta VIC_D054
        lda old_d016
        sta VIC_D016
        lda old_d031
        sta VIC_D031
        lda old_d030
        sta VIC_D030
        lda old_textx0
        sta TEXTXPOS0
        lda old_textx1
        sta TEXTXPOS1
        lda old_texty0
        sta TEXTYPOS0
        lda old_texty1
        sta TEXTYPOS1
        lda old_chr_count
        sta CHRCOUNT
        lda old_d058
        sta VIC_D058
        lda old_d059
        sta VIC_D059
        lda old_disp_rows
        sta DISPROWS

        lda old_scrn0
        sta SCRNPTR0
        lda old_scrn1
        sta SCRNPTR1
        lda old_scrn2
        sta SCRNPTR2
        lda old_scrn3
        sta SCRNPTR3

        lda old_col0
        sta COLPTR0
        lda old_col1
        sta COLPTR1
        lda old_d05d
        sta VIC_D05D
        rts
