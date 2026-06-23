; ------------------------------------------------------------
; Joystick Input
; ------------------------------------------------------------
;
; When CRAM2K is enabled, $DC00-$DFFF is colour RAM from the CPU's point of
; view. To read CIA1 joystick port 2, briefly clear CRAM2K, read $DC00, then
; restore the previous $D030 value.
;
; This is safe in the current demo because interrupts stay disabled after
; `start` runs `sei`. If an IRQ is later added and it touches $DC00-$DFFF, it
; must not run during the CRAM2K-off window below.
; ------------------------------------------------------------

init_joystick:
        lda VIC_D030
        pha
        and #$fe
        sta VIC_D030

        lda #0
        sta CIA1_DDRA           ; port A inputs: joystick port 2 lines

        pla
        sta VIC_D030
        rts

read_joystick:
        ; Returns joystick state in A. Clobbers X.
        lda VIC_D030
        pha
        and #$fe
        sta VIC_D030           ; expose CIA/I/O instead of colour RAM

        lda CIA1_PRA
        tax

        pla
        sta VIC_D030           ; restore CRAM2K state for renderer writes
        txa
        rts
