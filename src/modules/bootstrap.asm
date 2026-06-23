; ------------------------------------------------------------
; BASIC Bootstrap
; ------------------------------------------------------------
;
; BASIC 65 loader program:
;   10 BANK 0
;   20 SYS 8224
;
; The explicit BANK keeps SYS pointed at the same bank as the assembled code.
; ------------------------------------------------------------

* = BASIC_START

        .word basic_sys
        .word 10
        .byte $fe,$02,$30
        .byte 0
basic_sys:
        .word basic_end
        .word 20
        .byte $9e
        .text "8224"
        .byte 0
basic_end:
        .word 0
