#include <xc.inc>

; ---------------------------
; Constants (RAM addresses)
; ---------------------------
FL      EQU 0x11
FLB     EQU 0x20
vals    EQU 0x50
vals2   EQU 0x58

; ---------------------------
; Code section
; ---------------------------
psect code, abs

    org 0x0
    goto setup

org 0x100

; ---------------------------
; Setup
; ---------------------------
setup:
    bcf CFGS           ; point to Flash program memory
    bsf EEPGD          ; access Flash program memory
    
    ; Initialize variables
    clrf vals
    movlw 0xFF
    movwf vals2

    ; Configure PORT directions (all output)
    clrf TRISC
    clrf TRISD

    clrf PORTD         ; start at 0
    goto loop_up



; Count up 0x00 ? 0xFF
loop_up:
    movff vals, PORTD
    call d1
    call delay

    incf vals, F
    bnz loop_up        ; if not zero, keep counting up

    ; When vals overflows from FF ? 00, set vals2 = FF and go down
    movlw 0xFF
    movwf vals2
    goto loop_down

; Count down 0xFF ? 0x00
loop_down:
    movff vals2, PORTD
    call d1
    call delay

    decf vals2, F
    bnz loop_down      ; if not zero, keep counting down

    ; When vals2 reaches 00, go back up
    goto loop_up


; ---------------------------
; Subroutine: Set delay counters
; ---------------------------
d1:
    movlw 0xFF
    movwf FL
    movlw 0xFF
    movwf FLB
    return

; ---------------------------
; Delay routine
; ---------------------------
delay:
first:
    decfsz FL, F
    bra second
    return

second:
    decfsz FLB, F
    bra second
    movlw 0xFF
    movwf FLB
    bra first

    end
