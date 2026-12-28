*----------------------------------------------------------------------
* text.s - the text writer
*----------------------------------------------------------------------

*----------------------------------------------------------------------------
* Script command 8: show one page of text.
*----------------------------------------------------------------------------
TextPage:
	bsr.w	InitSprites
	lea	TextScr,a0			; clear the text screen
.loop
	clr.w	(a0)+
	cmp.l	#EndMem,a0
	bne.s	.loop
	move.l	TextPalPtr,a1			; next palette
	addq.l	#2,TextPalPtr
	lea	TextPals,a0
	add.w	(a1),a0
	lea	TextCols,a1
	move.w	#6,d7
.loop2
	move.w	(a0)+,(a1)
	addq.w	#4,a1
	dbf	d7,.loop2
	move.l	#TextCop,COP2LC(a6)		; copper list
	move.l	#TextIrq,IrqJump		; start the writer
.loop3
	cmpi.b	#2,TextState			; wait until the page is finished
	bne.s	.loop3

TextOut:
	move.w	#15,d7
	clr.b	VBFlag
.loop
	tst.b	VBFlag
	beq.s	.loop
	move.w	#6,d6
	lea	TextCols,a0
	clr.w	d1
.loop2
	move.w	(a0),d0
	bsr.w	FadeColour
	move.w	d0,(a0)
	addq.w	#4,a0
	dbf	d6,.loop2
	clr.b	VBFlag
	dbf	d7,.loop
	move.l	#EmptyCop,COP2LC(a6)
	rts

*----------------------------------------------------------------------------
* Script command $e: the same, but load the next file while it writes
*----------------------------------------------------------------------------
TextLoad:
	bsr.w	InitSprites
	lea	TextScr,a0
.loop
	clr.w	(a0)+
	cmp.l	#EndMem,a0
	bne.s	.loop
	move.l	TextPalPtr,a1
	addq.l	#2,TextPalPtr
	lea	TextPals,a0
	add.w	(a1),a0
	lea	TextCols,a1
	move.w	#6,d7
.loop2
	move.w	(a0)+,(a1)
	addq.w	#4,a1
	dbf	d7,.loop2
	move.l	#TextCop,COP2LC(a6)
	move.l	#TextIrq,IrqJump		; start the writer first..
	bsr.w	LoadNext			; ..then load
.loop3
	cmpi.b	#2,TextState
	bne.s	.loop3
	bra.w	TextOut
TextState:					; 0 = write, 1 = let the pattern finish, 2 = ready
	dc.b	$00
	dc.b	$ff

*----------------------------------------------------------------------------
* The sprites: back to the upper left corner
*----------------------------------------------------------------------------
InitSprites:
	move.b	#64,Spr0+1
	move.b	#56,Spr1+1
	move.b	#48,Spr2+1
	move.b	#40,Spr3+1
	move.b	#32,Spr4+1
	move.b	#24,Spr5+1
	move.b	#16,Spr6+1
	move.b	#8,Spr7+1
	clr.b	Spr0+3				; bit 8 of the y positions
	clr.b	Spr1+3
	clr.b	Spr2+3
	clr.b	Spr3+3
	clr.b	Spr4+3
	clr.b	Spr5+3
	clr.b	Spr6+3
	clr.b	Spr7+3
	move.b	#108,Spr0			; first line, last line
	move.b	#124,Spr0+2
	move.b	#108,Spr1
	move.b	#124,Spr1+2
	move.b	#108,Spr2
	move.b	#124,Spr2+2
	move.b	#108,Spr3
	move.b	#124,Spr3+2
	move.b	#108,Spr4
	move.b	#124,Spr4+2
	move.b	#108,Spr5
	move.b	#124,Spr5+2
	move.b	#108,Spr6
	move.b	#124,Spr6+2
	move.b	#108,Spr7
	move.b	#124,Spr7+2
	rts

TextIrq:
	cmpi.b	#2,TextState
	beq.s	.skip2
	bsr.s	MoveWipe			; the pattern
	bsr.w	WriteLetter			; the letters
	tst.b	TextState
	bne.s	.skip
	cmpi.w	#30,TextWait			; the long pause is after the last letter
	bne.s	.skip2
	move.b	#1,TextState
	rts
.skip
	cmpi.w	#7,TextWait			; wait for the pattern
	bne.s	.skip2
	move.b	#2,TextState
	move.l	#DoNothing,IrqJump		; stop
	rts
.skip2
	rts
WipeAnim:
	dc.l	WipeGfx-2

*----------------------------------------------------------------------------
* Move the pattern to the right. The 3 frames of animation lie side by side in
* WipeGfx, so the next frame is just 1 word further on.
*----------------------------------------------------------------------------
MoveWipe:
	cmpi.w	#7,TextWait			; just before a new line?
	bne.w	WipeFrame
	move.l	#WipeGfx-2,WipeAnim
	move.b	#64,Spr0+1			; go left
	move.b	#56,Spr1+1
	move.b	#48,Spr2+1
	move.b	#40,Spr3+1
	move.b	#32,Spr4+1
	move.b	#24,Spr5+1
	move.b	#16,Spr6+1
	move.b	#8,Spr7+1
	clr.b	Spr0+3
	clr.b	Spr1+3
	clr.b	Spr2+3
	clr.b	Spr3+3
	clr.b	Spr4+3
	clr.b	Spr5+3
	clr.b	Spr6+3
	clr.b	Spr7+3

WipeDown:
	addi.b	#16,Spr0
	addi.b	#16,Spr0+2
	addi.b	#16,Spr1
	addi.b	#16,Spr1+2
	addi.b	#16,Spr2
	addi.b	#16,Spr2+2
	addi.b	#16,Spr3
	addi.b	#16,Spr3+2
	addi.b	#16,Spr4
	addi.b	#16,Spr4+2
	addi.b	#16,Spr5
	addi.b	#16,Spr5+2
	addi.b	#16,Spr6
	addi.b	#16,Spr6+2
	addi.b	#16,Spr7
	addi.b	#16,Spr7+2
	bcc.s	.skip				; carry from the last one: line 256
	move.b	#2,Spr0+3
	move.b	#2,Spr1+3
	move.b	#2,Spr2+3
	move.b	#2,Spr3+3
	move.b	#2,Spr4+3
	move.b	#2,Spr5+3
	move.b	#2,Spr6+3
	move.b	#2,Spr7+3
.skip
	move.l	TextPtr,a0			; skip empty lines
	addq.l	#1,TextPtr
	move.b	(a0),d0
	cmpi.b	#1,d0
	bne.w	WipeFrame
	addi.w	#$780,TextPosLo			; 16 lines*120
	cmpi.l	#TextScrEnd,TextPos		; end of the page?
	bne.w	WipeDown
	move.l	#TextScr,TextPos
	move.w	#44,TextWait
	eori.b	#6,Spr0+3			; ..up again: clear the y bits
	eori.b	#6,Spr1+3
	eori.b	#6,Spr2+3
	eori.b	#6,Spr3+3
	eori.b	#6,Spr4+3
	eori.b	#6,Spr5+3
	eori.b	#6,Spr6+3
	eori.b	#6,Spr7+3

WipeFrame:
	addq.l	#2,WipeAnim
	cmpi.l	#WipeGfx+6,WipeAnim		; 3 pictures
	bne.s	.skip
	move.l	#WipeGfx,WipeAnim
	clr.w	d0
	move.b	Spr7+1,d0
	cmpi.w	#240,d0				; right border?
	bpl.s	.skip
	addq.b	#8,Spr0+1			; 16 pixels to the right (every 3rd frame)
	addq.b	#8,Spr1+1
	addq.b	#8,Spr2+1
	addq.b	#8,Spr3+1
	addq.b	#8,Spr4+1
	addq.b	#8,Spr5+1
	addq.b	#8,Spr6+1
	addq.b	#8,Spr7+1
.skip
	lea	Spr0Dat,a2			; copy the picture to the sprites
	move.l	WipeAnim,a3
	move.w	#6,d6
.loop
	move.l	a3,a0
	move.l	a0,a1
	add.w	#$260,a1
	move.w	#15,d7
	cmp.l	#WipeGfx+38,a0			; outside?
	bpl.s	WipeEmpty
.loop2
	move.w	(a0),(a2)+
	move.w	(a1),(a2)+
	add.w	#38,a0
	add.w	#38,a1
	dbf	d7,.loop2
	addq.w	#6,a3
	addq.l	#Vec_Reset,a2
	dbf	d6,.loop
	rts

WipeEmpty:
	clr.w	(a2)+
	clr.w	(a2)+
	dbf	d7,WipeEmpty
	rts

*----------------------------------------------------------------------------
* One letter every 3rd frame. 0 = back to the first page, 1 = empty line,
* 2 = start of a line.
*----------------------------------------------------------------------------
WriteLetter:
	subq.w	#1,TextWait
	bne.w	TextRts
	move.w	#3,TextWait			; speed
	clr.l	d0
.loop
	move.l	TextPtr,a0
	addq.l	#1,TextPtr			; next letter
	move.b	(a0)+,d0
	bne.s	PutLetter
	move.l	#TextPages,TextPtr		; end of all texts
	bra.s	.loop

PutLetter:
	move.l	TextPos,d1
	add.w	TextX,d1
	addi.w	#2,TextX
	cmpi.w	#40,TextX			; 20 letters
	bne.s	.skip
	clr.w	TextX
	move.w	#20,TextWait			; new line: wait for the pattern
	addi.w	#$780,TextPosLo			; 16 lines*3 planes*40 bytes
	cmpi.l	#TextScrEnd,TextPos
	bne.s	.skip
	move.l	#TextScr,TextPos
	move.w	#44,TextWait			; pause to read it
.skip
	lea	TextFont-2,a1
	lea	CharTab,a0
	move.b	0(a0,d0.w),d0
	beq.s	PutSpace
	lsl.w	#1,d0
	add.w	d0,a1				; 16x15 pixels, 3 planes
	move.w	#14,d7
	move.l	d1,a2
.loop
	move.w	(a1),(a2)
	move.w	$60(a1),$28(a2)
	move.w	$c0(a1),$50(a2)
	add.w	#$120,a1
	add.w	#120,a2
	dbf	d7,.loop

TextRts:
	rts

PutSpace:
	move.w	#14,d7
	move.l	d1,a2
.loop
	clr.w	(a2)
	clr.w	$28(a2)
	clr.w	$50(a2)
	add.w	#120,a2
	dbf	d7,.loop
	rts
TextPos:
	dc.w	$0007
TextPosLo:
	dc.w	$bc00
TextX:
	dc.w	$0000
TextWait:
	dc.w	$0007
TextPtr:
	dc.l	TextPages
TextCop:
	dc.w	$7407,$fffe			; wait line 116
	dc.w	COLOR00,$0000
	dc.w	BPLCON0,$0200			; 0 bitplanes
	dc.w	DIWSTRT,$7c81
	dc.w	DIWSTOP,$2cc1
	dc.w	DDFSTRT,$0038
	dc.w	DDFSTOP,$00d0
	dc.w	BPLCON1,$0000
	dc.w	BPLCON2,$0024
	dc.w	BPL1MOD,$0050
	dc.w	BPL2MOD,$0050
	dc.w	BPL1PTH,TextScr>>16,BPL1PTL,TextScr&$ffff
	dc.w	BPL2PTH,$0007
	dc.w	BPL2PTL,$bc28
	dc.w	BPL3PTH,$0007
	dc.w	BPL3PTL,$bc50
	dc.w	COLOR01
TextCols:
	dc.w	$0000
	dc.w	COLOR02,$0000
	dc.w	COLOR03,$0000
	dc.w	COLOR04,$0000
	dc.w	COLOR05,$0000
	dc.w	COLOR06,$0000
	dc.w	COLOR07,$0000
	dc.w	COLOR17,$0000
	dc.w	COLOR18,$0000
	dc.w	COLOR19,$0000
	dc.w	COLOR21,$0000
	dc.w	COLOR22,$0000
	dc.w	COLOR23,$0000
	dc.w	COLOR25,$0000
	dc.w	COLOR26,$0000
	dc.w	COLOR27,$0000
	dc.w	COLOR29,$0000
	dc.w	COLOR30,$0000
	dc.w	COLOR31,$0000
	dc.w	$7c01,$fffe			; wait line 124
	dc.w	BPLCON0,$3200			; 3 bitplanes
	dc.w	$ffe1,$fffe			; wait line 255
	dc.w	$0ce1,$fffe			; wait line 12
	dc.w	BPLCON0,$0200			; 0 bitplanes
	dc.w	COPJMP1,$0000
	dc.w	$ffff,$fffe			; end of list
