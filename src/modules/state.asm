; ------------------------------------------------------------
; Runtime State / Tables
; ------------------------------------------------------------
;
; Ball tables are parallel arrays indexed 0..NUM_BALLS-1. Horizontal positions
; are 16-bit pixel coordinates. Vertical positions are character rows because
; the sample keeps the soft sprites aligned to 8-pixel rows.
;
; The row offset table is:
;   offset = row * ROW_BYTES
; ------------------------------------------------------------

frame_count:
        .byte 0

ball_index:
        .byte 0
move_amount:
        .byte 0

current_x_lo:
        .byte 0
current_x_hi:
        .byte 0
current_row:
        .byte 0

tile_left:
        .byte 0
tile_right:
        .byte 0

bg_row_seed:
        .byte 0
bg_tile_index:
        .byte 0

ball_x_lo:
        .byte $08,$20,$38,$50,$68,$80,$98,$b0,$c8,$e0
        .byte $f8,$10,$28,$14,$44,$74,$a4,$d4,$04,$30

ball_x_hi:
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00
        .byte $00,$01,$01,$00,$00,$00,$00,$00,$01,$01

ball_yrow:
        .byte 1,3,5,7,9,11,13,15,17,19
        .byte 21,2,4,6,8,10,12,14,16,18

; Signed two's-complement pixel speeds.

ball_dx:
        .byte 1,2,3,4,$ff,$fe,$fd,$fc,2,3
        .byte $ff,$fe,4,$fd,1,$fc,2,$fe,3,$ff

; Signed row speeds: 1 = down, $ff = up.

ball_dy:
        .byte 1,$ff,1,$ff,1,$ff,1,$ff,1,$ff
        .byte 1,$ff,1,$ff,1,$ff,1,$ff,1,$ff

row_overlay_next:
        .fill DISPLAY_ROWS, OVERLAY_OFFSET

old_d030:
        .byte 0
old_d031:
        .byte 0
old_d016:
        .byte 0
old_textx0:
        .byte 0
old_textx1:
        .byte 0
old_texty0:
        .byte 0
old_texty1:
        .byte 0
old_d054:
        .byte 0
old_d05d:
        .byte 0
old_chr_count:
        .byte 0
old_d058:
        .byte 0
old_d059:
        .byte 0
old_disp_rows:
        .byte 0

old_scrn0:
        .byte 0
old_scrn1:
        .byte 0
old_scrn2:
        .byte 0
old_scrn3:
        .byte 0

old_col0:
        .byte 0
old_col1:
        .byte 0

row_offset_lo:
        .byte $00,$50,$a0,$f0,$40,$90,$e0,$30,$80,$d0
        .byte $20,$70,$c0,$10,$60,$b0,$00,$50,$a0,$f0
        .byte $40,$90,$e0,$30,$80

row_offset_hi:
        .byte $00,$00,$00,$00,$01,$01,$01,$02,$02,$02
        .byte $03,$03,$03,$04,$04,$04,$05,$05,$05,$05
        .byte $06,$06,$06,$07,$07
