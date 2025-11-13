#include <xc.inc>
 
extrn	UART_Setup, UART_Transmit_Message  ; external subroutines
extrn	LCD_Setup, LCD_Write_Message, LCD_Send_Byte_I,LCD_delay_x4us
 
psect	udata_acs   ; reserve data space in access ram
counter:    ds 1    ; reserve one byte for a counter variable
delay_count: ds 1    ; reserve one byte for counter in the delay routine    
 
psect	udata_bank4 ; reserve data anywhere in RAM (here at 0x400)
myArray:    ds 0x80 ; reserve 128 bytes for message data
myText:    ds 0x80 ; reserve 128 bytes for message data
 
    
psect	data    
	; ******* myTable, data in programme memory, and its length *****
myTable:
	db	'H','e','l','l','o',' ','W','o','r','l','d',' ', 0x0a
					; message, plus carriage return
	myTable_l   EQU	13	; length of data
	align	2
 
myData:
	db	'e','f','e',' ','G', 0x0a; message, plus carriage return
	myTable_2   EQU	6	; length of data
	align	2
 
	
psect	code, abs	
rst: 	org 0x0
	goto	setup
	; ******* Programme FLASH read Setup Code ***********************
setup:	bcf	CFGS	; point to Flash program memory  
	bsf	EEPGD 	; access Flash program memory
	call	UART_Setup	; setup UART
	call	LCD_Setup	; setup UART
	goto	start
	; ******* Main programme ****************************************
start: 	lfsr	0, myArray	; Load FSR0 with address in RAM	
	movlw	low highword(myTable)	; address of data in PM
	movwf	TBLPTRU, A		; load upper bits to TBLPTRU
	movlw	high(myTable)	; address of data in PM
	movwf	TBLPTRH, A		; load high byte to TBLPTRH
	movlw	low(myTable)	; address of data in PM
	movwf	TBLPTRL, A		; load low byte to TBLPTRL
	movlw	myTable_l	; bytes to read
	movwf 	counter, A		; our counter register
loop: 	tblrd*+			; one byte from PM to TABLAT, increment TBLPRT
	movff	TABLAT, POSTINC0; move data from TABLAT to (FSR0), inc FSR0	
	decfsz	counter, A		; count down to zero
	bra	loop		; keep going until finished
	movlw	myTable_l	; output message to UART
	lfsr	2, myArray
	call	UART_Transmit_Message



	movlw	myTable_l	; output message to LCD
	addlw	0xff		; don't send the final carriage return to LCD
	lfsr	2, myArray
	call	LCD_Write_Message
	call	sec_line_lcd
	call	start_2
l_2:	tblrd*+			; one byte from PM to TABLAT, increment TBLPRT
	movff	TABLAT, POSTINC1; move data from TABLAT to (FSR0), inc FSR0	
	decfsz	counter, A		; count down to zero
	bra	l_2		; keep going until finished	
	movlw	myTable_2	; output message to LCD
	addlw	0xff		; don't send the final carriage return to LCD
	lfsr	2, myText
	call	LCD_Write_Message
	call	Idle_loop
	goto	$		; goto current line in code
start_2:
	lfsr  1, myText
	movlw	low highword(myData)
	movwf	TBLPTRU, A		; load upper bits to TBLPTRU
	movlw	high(myData)	; address of data in PM
	movwf	TBLPTRH, A		; load high byte to TBLPTRH
	movlw	low(myData)	; address of data in PM
	movwf	TBLPTRL, A		; load low byte to TBLPTRL
	movlw	myTable_2	    ; bytes to read
	movwf 	counter, A		; our counter register
	return
sec_line_lcd:
	movlw	0xC0
	call	LCD_Send_Byte_I
	movlw	10
	call	LCD_delay_x4us
	return
Idle_loop:
	btfss PORTD,0
	bra Idle_loop
	call clear
	return; a delay subroutine if you need one, times around loop in delay_count
delay:	decfsz	delay_count, A	; decrement until zero
	bra	delay
	return
 
	
clear:
	movlw	00000001B	; display clear
	call	LCD_Send_Byte_I
	return

	end	rst