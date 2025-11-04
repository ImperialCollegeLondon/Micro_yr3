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
; Setup: Flash config
; ---------------------------
setup:
    bcf CFGS       ; point to Flash program memory
    bsf EEPGD      ; access Flash program memory
    goto start

; ---------------------------
; Main program
; ---------------------------
start:
    ; Initialize RAM variables
    movlw 0x00
    movwf vals
    movlw 0xFF
    movwf vals2

    ; Set PORT directions
    movlw 0x00
    movwf TRISC
    movwf TRISD

    ; Initial PORTD pattern
    movlw 0x00
    movwf PORTD

loop_1:
    movff vals, PORTD
    call d1
    call delay
    call delay
    call delay
    call delay
    call delay
    call delay
    call delay
    call delay
    
    incf vals, F
    movlw 0xFF
    subwf vals, W, A
    btfsc CARRY
    clrf vals
    bra loop_2

loop_2:
    movff vals2, PORTD
    call d1
    
    call delay
    call delay
    call delay
    call delay
    call delay
    call delay
    call delay
    call delay
    
    decf vals2, F
    movlw 0x00
    subwf vals2, W
    btfsc CARRY
    movlw 0xFF
    movwf vals2
    bra loop_1

; ---------------------------
; Subroutine: set FL and FLB for delay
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
