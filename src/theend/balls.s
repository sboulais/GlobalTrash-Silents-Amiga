*----------------------------------------------------------------------
* balls.s - raytraced balls
*----------------------------------------------------------------------

Balls:
	move.w	#800,d5				; 801 frames
.loop
	cmpi.b	#$fc,VHPOSR(a6)			; line $fc: after the pictures
	bne.s	.loop
	bsr.s	BallsFade			; fade colours in the one frame..
	bsr.w	BallsNext			; ..and next picture in the other
	cmpi.w	#32,d5				; 32 frames left: fade out
	bne.s	.skip
	move.b	#1,BallsOut
.skip
	dbf	d5,.loop
	rts

BallsFade:
	eori.b	#1,BallsToggle
	beq.s	BallsRts
	tst.b	BallsOut
	beq.s	BallsFadeIn
	lea	BallCols,a1
	move.w	#31,d7
	clr.w	d1				; to black
.loop
	move.w	(a1),d0
	bsr.s	FadeColour
	move.w	d0,(a1)
	addq.w	#4,a1
	dbf	d7,.loop

BallsRts:
	rts

BallsFadeIn:
	lea	BallPal,a0
	lea	BallCols,a1
	move.w	#31,d7
.loop
	move.w	(a0)+,d1
	move.w	(a1),d0
	bsr.s	FadeColour
	move.w	d0,(a1)
	addq.w	#4,a1
	dbf	d7,.loop
	rts
BallsOut:
	dc.b	$00
BallsToggle:
	dc.b	$00

*----------------------------------------------------------------------------
* d0 = colour now, d1 = the colour we want. One step for r, g and b.
*----------------------------------------------------------------------------
FadeColour:
	movem.l	d2-d3,-(sp)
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
	movem.l	(sp)+,d2-d3
	rts

BallsNo:
	rts

BallsNext:
	tst.b	BallsToggle			; every second frame
	bne.s	BallsNo
	addi.l	#$7468,AnimPtr			; next picture
	cmpi.l	#UnpEnd,AnimPtr			; the last one?
	bne.s	.skip
	move.l	#AnimData+26732,AnimPtr
.skip
	move.l	AnimPtr,d0			; 5 bitplanes
	move.w	d0,AnimPl1Lo
	swap	d0
	move.w	d0,AnimPl1Hi
	swap	d0
	addi.l	#$1748,d0
	move.w	d0,AnimPl2Lo
	swap	d0
	move.w	d0,AnimPl2Hi
	swap	d0
	addi.l	#$1748,d0
	move.w	d0,AnimPl3Lo
	swap	d0
	move.w	d0,AnimPl3Hi
	swap	d0
	addi.l	#$1748,d0
	move.w	d0,AnimPl4Lo
	swap	d0
	move.w	d0,AnimPl4Hi
	swap	d0
	addi.l	#$1748,d0
	move.w	d0,AnimPl5Lo
	swap	d0
	move.w	d0,AnimPl5Hi
	rts
AnimPtr:
	dc.l	Anim

*----------------------------------------------------------------------------
* The screen has 3 parts. Only the middle with the balls is animated, the
* top and the bottom are one picture. That saves 8*107 lines*5 planes!
*----------------------------------------------------------------------------
BallCop:
	dc.w	BPLCON0,$0200			; 0 bitplanes
	dc.w	COLOR00,$0000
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
	dc.w	DIWSTRT,$2c81
	dc.w	DIWSTOP,$2cc1
	dc.w	DDFSTRT,$0038
	dc.w	DDFSTOP,$00d0
	dc.w	BPLCON1,$0000
	dc.w	BPLCON2,$0000
	dc.w	BPL1MOD,$0000
	dc.w	BPL2MOD,$0000
	dc.w	$2001,$fffe			; wait line 32
	dc.w	COLOR00
BallCols:
	dc.w	$0000
	dc.w	COLOR01,$0000
	dc.w	COLOR02,$0000
	dc.w	COLOR03,$0000
	dc.w	COLOR04,$0000
	dc.w	COLOR05,$0000
	dc.w	COLOR06,$0000
	dc.w	COLOR07,$0000
	dc.w	COLOR08,$0000
	dc.w	COLOR09,$0000
	dc.w	COLOR10,$0000
	dc.w	COLOR11,$0000
	dc.w	COLOR12,$0000
	dc.w	COLOR13,$0000
	dc.w	COLOR14,$0000
	dc.w	COLOR15,$0000
	dc.w	COLOR16,$0000
	dc.w	COLOR17,$0000
	dc.w	COLOR18,$0000
	dc.w	COLOR19,$0000
	dc.w	COLOR20,$0000
	dc.w	COLOR21,$0000
	dc.w	COLOR22,$0000
	dc.w	COLOR23,$0000
	dc.w	COLOR24,$0000
	dc.w	COLOR25,$0000
	dc.w	COLOR26,$0000
	dc.w	COLOR27,$0000
	dc.w	COLOR28,$0000
	dc.w	COLOR29,$0000
	dc.w	COLOR30,$0000
	dc.w	COLOR31,$0000
	dc.w	BPL1PTH,(AnimData+5332)>>16,BPL1PTL,(AnimData+5332)&$ffff
	dc.w	BPL2PTH,(AnimData+7732)>>16,BPL2PTL,(AnimData+7732)&$ffff
	dc.w	BPL3PTH,(AnimData+10132)>>16,BPL3PTL,(AnimData+10132)&$ffff
	dc.w	BPL4PTH,(AnimData+12532)>>16,BPL4PTL,(AnimData+12532)&$ffff
	dc.w	BPL5PTH,(AnimData+14932)>>16,BPL5PTL,(AnimData+14932)&$ffff
	dc.w	BPLCON0,$5200			; 5 bitplanes
	dc.w	$6801,$fffe			; wait line 104
	dc.w	BPL1PTH
AnimPl1Hi:
	dc.w	$0003
	dc.w	BPL1PTL
AnimPl1Lo:
	dc.w	$e3d8
	dc.w	BPL2PTH
AnimPl2Hi:
	dc.w	$0003
	dc.w	BPL2PTL
AnimPl2Lo:
	dc.w	$fb20
	dc.w	BPL3PTH
AnimPl3Hi:
	dc.w	$0004
	dc.w	BPL3PTL
AnimPl3Lo:
	dc.w	$1268
	dc.w	BPL4PTH
AnimPl4Hi:
	dc.w	$0004
	dc.w	BPL4PTL
AnimPl4Lo:
	dc.w	$29b0
	dc.w	BPL5PTH
AnimPl5Hi:
	dc.w	$0004
	dc.w	BPL5PTL
AnimPl5Lo:
	dc.w	$40f8
	dc.w	$fd01,$fffe			; wait line 253
	dc.w	BPL1PTH,(AnimData+17332)>>16,BPL1PTL,(AnimData+17332)&$ffff
	dc.w	BPL2PTH,(AnimData+19212)>>16,BPL2PTL,(AnimData+19212)&$ffff
	dc.w	BPL3PTH,(AnimData+21092)>>16,BPL3PTL,(AnimData+21092)&$ffff
	dc.w	BPL4PTH,(AnimData+22972)>>16,BPL4PTL,(AnimData+22972)&$ffff
	dc.w	BPL5PTH,(AnimData+24852)>>16,BPL5PTL,(AnimData+24852)&$ffff
	dc.w	$ffff,$fffe			; end of list
BallPal:
	dc.w	$0000,$0fff,$0000,$0001,$0111,$0120,$0230,$0441
	dc.w	$0551,$0652,$0762,$0973,$0a83,$0b93,$0ca4,$0da4
	dc.w	$0eb4,$0b94,$0874,$0765,$0875,$0997,$0bb8,$0dda
	dc.w	$0eeb,$0bbb,$0cba,$0ca7,$0b95,$0ca6,$0540,$0308

*----------------------------------------------------------------------------
* This is the packer! It was called once by hand, when the pictures were in the
* memory, and then the result was saved. Nobody calls it now.
* $39000-$7fb80 -> the bits to $28000 and the bytes to $30d70.
*----------------------------------------------------------------------------
PackAnim:
	lea	AnimData+5268,a0
	lea	mt_data+20398,a1
	lea	AnimBits+8052,a2
	move.w	#-1,d0
.loop
	cmp.l	#UnpEnd,a0
	beq.s	.skip3
	addi.b	#1,d0				; bit 0-7
	cmpi.b	#8,d0
	bne.s	.skip
	clr.b	d0
	addq.w	#1,a1				; next byte with bits
.skip
	move.b	(a0)+,d1
	beq.s	.skip2
	move.b	d1,(a2)+			; not zero: save it, bit = 1
	bset.b	d0,(a1)
	bra.s	.loop
.skip2
	bclr.b	d0,(a1)				; zero: bit = 0
	bra.s	.loop
.skip3
	rts

*----------------------------------------------------------------------------
* One bit for each byte: 0 = the byte is zero, 1 = take the next byte. Unpack
* backwards to the end of the memory, on top of the packed data. We never write
* over anything we still need.
*----------------------------------------------------------------------------
UnpackAnim:
	lea	UnpEnd,a0			; end of memory
	move.l	#EndLeftover,a2			; packed bytes
	move.l	#AnimBits+36207,a1		; the bits
.loop
	btst.b	#7,(a1)
	beq.s	.skip
	move.b	-(a2),-(a0)
	bra.s	.skip2
.skip
	clr.b	-(a0)
.skip2
	btst.b	#6,(a1)
	beq.s	.skip3
	move.b	-(a2),-(a0)
	bra.s	.skip4
.skip3
	clr.b	-(a0)
.skip4
	btst.b	#5,(a1)
	beq.s	.skip5
	move.b	-(a2),-(a0)
	bra.s	.skip6
.skip5
	clr.b	-(a0)
.skip6
	btst.b	#4,(a1)
	beq.s	.skip7
	move.b	-(a2),-(a0)
	bra.s	.skip8
.skip7
	clr.b	-(a0)
.skip8
	btst.b	#3,(a1)
	beq.s	.skip9
	move.b	-(a2),-(a0)
	bra.s	.skip10
.skip9
	clr.b	-(a0)
.skip10
	btst.b	#2,(a1)
	beq.s	.skip11
	move.b	-(a2),-(a0)
	bra.s	.skip12
.skip11
	clr.b	-(a0)
.skip12
	btst.b	#1,(a1)
	beq.s	.skip13
	move.b	-(a2),-(a0)
	bra.s	.skip14
.skip13
	clr.b	-(a0)
.skip14
	btst.b	#0,(a1)
	beq.s	.skip15
	move.b	-(a2),-(a0)
	bra.s	.skip16
.skip15
	clr.b	-(a0)
.skip16
	subq.w	#1,a1				; next 8 bytes
	cmp.l	#mt_data+48553,a1
	bne.s	.loop
	rts
