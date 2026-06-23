; ------------------------------------------------------------
; Shared Configuration
; ------------------------------------------------------------
;
; Constants in this file are shared by the modules. Keeping them here makes the
; sample easier to retarget: change screen layout, sprite bounds, or register
; aliases in one place.
; ------------------------------------------------------------

; Program layout

BASIC_START     = $2001
CODE_START      = $2020

; VIC-visible buffers

SCREEN_BASE     = $4000      ; SEAM screen buffer
COLOR_BASE      = $d800      ; 2KB colour RAM CPU window when CRAM2K is enabled

; FCM/NCM tile data. Character number = byte address / 64.

FCM_BASE        = $3000
TILE0           = FCM_BASE / 64
TILE1           = TILE0 + 1
TILE2           = TILE0 + 2
TILE3           = TILE0 + 3
TILE_BLANK      = TILE0 + 4
TILE_BG0        = TILE_BLANK + 1

; RRB row layout.
;
; The visible row is 320 pixels wide. We cover it with 20 NCM background cells
; at 16 pixels each, then append five RRB overlay cells for the moving sprite.

RIGHT_EDGE      = 320
BASE_CELLS      = 20
OVERLAY_CELLS   = 5
ROW_CELLS       = BASE_CELLS + OVERLAY_CELLS
ROW_BYTES       = ROW_CELLS * 2
OVERLAY_OFFSET  = BASE_CELLS * 2

DISPLAY_CHARS   = ROW_CELLS
DISPLAY_ROWS    = 25

MAX_X           = 304        ; 320 - 16 pixel soft sprite width
MAX_YROW        = 23         ; 25 rows - 2 sprite rows

; Text area origin. These values center/position the 320x200-ish display the
; same way as the local MEGA65 FCM examples.

TEXT_ORIGIN_X   = $0050
TEXT_ORIGIN_Y   = $0069

; VIC-IV / VIC-III / CIA registers used by this sample.

VIC_KEY         = $d02f
BORDER          = $d020
BGCOLOUR        = $d021
VIC_D016        = $d016
VIC_D030        = $d030
VIC_D031        = $d031
TEXTXPOS0       = $d04c
TEXTXPOS1       = $d04d
TEXTYPOS0       = $d04e
TEXTYPOS1       = $d04f
VIC_D054        = $d054
VIC_D05D        = $d05d
CHRCOUNT        = $d05e
VIC_D058        = $d058
VIC_D059        = $d059
SCRNPTR0        = $d060
SCRNPTR1        = $d061
SCRNPTR2        = $d062
SCRNPTR3        = $d063
COLPTR0         = $d064
COLPTR1         = $d065
DISPROWS        = $d07b
RASTER          = $d012

CIA1_PRA        = $dc00      ; joystick port 2, active low
CIA1_DDRA       = $dc02

CINT            = $ff81

; Joystick bits, active low

JOY_UP          = %00000001
JOY_DOWN        = %00000010
JOY_LEFT        = %00000100
JOY_RIGHT       = %00001000
JOY_FIRE        = %00010000

; Colour-RAM attribute flags used by RRB/SEAM cells.

GOTOX           = $10
GOTOX_TRANS     = $90        ; GOTOX + transparent/background suppression
NCM             = $08        ; 16-pixel-wide nibble colour mode
FCM_FALLBACK_COLOUR = 1      ; FCM pixel value $ff uses colour byte 1

; Zero-page scratch pointers used by the row renderer.

scrptr          = $fb
colptr          = $fd
