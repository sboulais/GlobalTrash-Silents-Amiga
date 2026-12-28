*----------------------------------------------------------------------
* main.s - fade in, fade out
*----------------------------------------------------------------------

PicturePart:
	lea	PicCop,a0			; copy the start of the copperlist
	lea	PicLeftover,a1
.loop
	move.l	(a0)+,d0
	cmpi.l	#-2,d0
	beq.w	.skip
	move.l	d0,(a1)+
	bra.w	.loop
.skip
	move.l	a1,FadeInPtr			; first line with colours
	move.l	a1,FadeOutPtr
	move.l	#$4e1fffe,d1			; line 4, position $e1
	move.w	#150,d7				; 151 lines
.loop2
	move.w	#$180,d0			; 32 colours, all black
	move.w	#31,d6
.loop3
	move.w	d0,(a1)+
	clr.w	(a1)+
	addi.w	#2,d0
	dbf	d6,.loop3
	move.l	d1,(a1)+
	addi.l	#$2000000,d1			; every second line
	dbf	d7,.loop2
	move.l	#-2,(a1)
	lea	CUSTOM,a6			; go
	move.l	#PicLeftover,COP1LC(a6)
	move.w	d0,COPJMP1(a6)
	move.w	#500,d5				; 500 frames
.loop4
	cmpi.b	#$38,VHPOSR(a6)			; wait for line 312
	bne.s	.loop4
	tst.b	5(a6)
	beq.s	.loop4
	bsr.w	FadeWindow
	dbf	d5,.loop4

*----------------------------------------------------------------------------
* Fade out. All lines have the same colours now, so the first is
* enough: put the end of the copperlist after it.
*----------------------------------------------------------------------------
PicFadeOut:
FadeOutPtr	equ	*+2			; patched by the program
	move.l	#0,a0
	move.l	a0,FadeOutPtr2
	move.l	#-2,$84(a0)
	move.w	#15,d6				; 16 steps
.loop
	cmpi.b	#$38,VHPOSR(a6)
	bne.s	.loop
	tst.b	5(a6)
	beq.s	.loop
	bsr.w	FadeAll
	dbf	d6,.loop
	rts

FadeAll:
FadeOutPtr2	equ	*+2			; patched by the program
	move.l	#0,a0
	addq.w	#2,a0
	move.w	#31,d7
	clr.w	d1				; to black
.loop
	move.w	(a0),d0
	bsr.w	PicFade
	move.w	d0,(a0)
	addq.w	#4,a0
	dbf	d7,.loop
	rts

FadeWindow:
FadeInPtr	equ	*+2			; patched by the program
	move.l	#0,a0
	addq.w	#2,a0
	move.w	#15,d7				; 16 lines
.loop
	move.w	#31,d6
	lea	PicPal,a1
.loop2
	move.w	(a0),d0
	move.w	(a1)+,d1			; right colour already?
	cmp.w	d0,d1
	beq.w	.skip
	bsr.w	PicFade
	move.w	d0,(a0)
.skip
	addq.w	#4,a0
	dbf	d6,.loop2
	addq.w	#4,a0				; jump over the wait
	dbf	d7,.loop
	addq.w	#1,FadeLine			; move the window one line down
	cmpi.w	#140,FadeLine
	bpl.w	FadeReady
	addi.l	#132,FadeInPtr
	rts

FadeReady:
	subq.w	#1,PicWait
	rts
PicWait:					; counted down, but not used
	dc.w	$0064
FadeLine:
	dc.w	$0000

*----------------------------------------------------------------------------
* d0 = colour now, d1 = the colour we want. One step for r, g and b.
*----------------------------------------------------------------------------
PicFade:
	move.w	d0,d2
	move.w	d1,d3
	lsr.w	#8,d3				; red
	lsr.w	#8,d2
	cmp.b	d3,d2
	bmi.s	.skip
	beq.s	.skip2
	subi.w	#$200,d0
.skip
	addi.w	#$100,d0
.skip2
	move.b	d0,d2				; green
	move.b	d1,d3
	andi.w	#$f0,d2
	andi.w	#$f0,d3
	cmp.w	d3,d2
	bmi.s	.skip3
	beq.s	.skip4
	subi.b	#32,d0
.skip3
	addi.b	#16,d0
.skip4
	move.b	d0,d2				; blue
	move.b	d1,d3
	andi.b	#$f,d2
	andi.b	#$f,d3
	cmp.b	d3,d2
	bmi.s	.skip5
	beq.s	.skip6
	subi.b	#2,d0
.skip5
	addi.b	#1,d0
.skip6
	rts
PicCop:
	dc.w	BPLCON0,$0200			; 0 bitplanes
	dc.w	COLOR00,$0000
	dc.w	BPLCON1,$00ff
	dc.w	SPR0PTH,$0000
	dc.w	SPR0PTL,$0000
	dc.w	SPR1PTH,$0000
	dc.w	SPR1PTL,$0000
	dc.w	SPR2PTH,$0000
	dc.w	SPR2PTL,$0000
	dc.w	SPR3PTH,$0000
	dc.w	SPR3PTL,$0000
	dc.w	SPR4PTH,$0000
	dc.w	SPR4PTL,$0000
	dc.w	SPR5PTH,$0000
	dc.w	SPR5PTL,$0000
	dc.w	SPR6PTH,$0000
	dc.w	SPR6PTL,$0000
	dc.w	SPR7PTH,$0000
	dc.w	SPR7PTL,$0000
	dc.w	DIWSTRT,$1461
	dc.w	DIWSTOP,$36d1
	dc.w	DDFSTRT,$0028
	dc.w	DDFSTOP,$00d8
	dc.w	BPLCON2,$0000
	dc.w	BPL1MOD,$0000
	dc.w	BPL2MOD,$0000
	dc.w	BPLCON0,$5200			; 5 bitplanes
	dc.w	BPL1PTH,PicGfx>>16,BPL1PTL,PicGfx&$ffff
	dc.w	BPL2PTH,(PicGfx+13340)>>16,BPL2PTL,(PicGfx+13340)&$ffff
	dc.w	BPL3PTH,(PicGfx+26680)>>16,BPL3PTL,(PicGfx+26680)&$ffff
	dc.w	BPL4PTH,(PicGfx+40020)>>16,BPL4PTL,(PicGfx+40020)&$ffff
	dc.w	BPL5PTH,(PicGfx+53360)>>16,BPL5PTL,(PicGfx+53360)&$ffff
	dc.w	$ffff,$fffe			; end of list
PicPal:
	dc.w	$0000,$0e80,$0fa0,$0039,$0038,$0037,$0036,$0614
	dc.w	$0187,$0176,$0165,$0154,$0043,$0032,$0c75,$0a64
	dc.w	$0fc9,$0fb8,$0fa7,$0f96,$0f85,$0e64,$0c54,$0b43
	dc.w	$0a33,$0923,$0813,$0713,$0613,$0513,$0413,$0313
PicGfx:						; bitplane after bitplane
	incbin	"data/gfx/picture_368x290x5_ni.raw"	; 66700 bytes

*----------------------------------------------------------------------------
* The copperlist is made here when the program runs. The disk has
* the first $120 bytes of it: the memory was saved after a test run!
*----------------------------------------------------------------------------
PicLeftover:
	incbin	"data/leftovers/picture_tail.bin"	; 288 bytes
