*----------------------------------------------------------------------
* ship.s - raytraced spaceship
*----------------------------------------------------------------------

*----------------------------------------------------------------------------
* Script command 6. An animation that was made with a raytracer. 36 frames.
* The frames are packed: 1 bit for each byte position (192*60 pixels), if it is
* 0 all four planes are 0 there, else 4 bytes follow.
*----------------------------------------------------------------------------
Ship:
	lea	ShipScr,a0
	move.w	#$b3f,d7
.loop
	clr.l	(a0)+
	dbf	d7,.loop
	move.l	#ShipCop,COP2LC(a6)
	clr.b	VBFlag
.loop2
	tst.b	VBFlag
	beq.s	.loop2
	bsr.s	ShipFade			; fade once..
	bsr.w	ShipFrame			; ..unpack one frame..
	bsr.s	ShipFade			; ..fade again, 25 fps
	clr.b	VBFlag
	subq.w	#1,ShipCnt
	bne.s	.loop2
	move.l	#EmptyCop,COP2LC(a6)
	rts
ShipCnt:
	dc.w	$00fa
	dc.w	$0000

ShipFade:
	cmpi.w	#18,ShipCnt			; last 18 frames: fade out
	bpl.s	ShipIn
	lea	ShipCols,a0
	move.w	#14,d7
	clr.w	d1
.loop
	move.w	(a0),d0
	bsr.w	FadeColour
	move.w	d0,(a0)
	addq.w	#4,a0
	dbf	d7,.loop
	rts

ShipIn:
	lea	ShipCols,a0
	lea	ShipPal,a1
	move.w	#14,d7
.loop
	move.w	(a0),d0
	move.w	(a1)+,d1
	bsr.w	FadeColour
	move.w	d0,(a0)
	addq.w	#4,a0
	dbf	d7,.loop
	rts
ShipPal:
	dc.w	$0113,$0224,$0335,$0446,$0557,$0668,$0779,$088a
	dc.w	$099b,$0aac,$0bbd,$0cce,$0ddf,$0eef,$0fff

ShipFrame:
	move.l	ShipScreen,a0
	move.l	ShipMaskPtr,a1
	move.l	ShipDataPtr,a2
	move.w	#179,d7				; 180 mask bytes = 1440 bytes a plane

ShipByte:
	clr.b	d6
	move.b	(a1)+,d4

ShipBit:
	btst.l	d6,d4				; bit 0 is the first
	bne.s	ShipCopy
	clr.b	$5a0(a0)			; nothing here
	clr.b	$b40(a0)
	clr.b	$10e0(a0)
	clr.b	(a0)+
	bra.s	ShipNextBit

ShipCopy:
	move.b	(a2)+,(a0)+
	move.b	(a2)+,$59f(a0)
	move.b	(a2)+,$b3f(a0)
	move.b	(a2)+,$10df(a0)

ShipNextBit:
	addq.b	#1,d6
	cmpi.b	#8,d6
	bne.s	ShipBit
	dbf	d7,ShipByte
	move.l	a2,ShipDataPtr
	move.w	ShipScreen+2,d0			; swap screens
	move.w	ShipScrLo2,ShipScreen+2
	move.w	d0,ShipScrLo2
	move.w	d0,ShipPl1
	addi.w	#$5a0,d0
	move.w	d0,ShipPl2
	addi.w	#$5a0,d0
	move.w	d0,ShipPl3
	addi.w	#$5a0,d0
	move.w	d0,ShipPl4
	addi.l	#180,ShipMaskPtr
	cmpi.l	#ShipData,ShipMaskPtr		; last frame? start again
	bne.s	.skip
	move.l	#ShipMasks,ShipMaskPtr
	move.l	#ShipData,ShipDataPtr
	subi.w	#16,ShipAngle			; for the routine below. It is not in use, but this was forgotten
.skip
	rts
ShipMaskPtr:
	dc.l	ShipMasks
ShipDataPtr:
	dc.l	ShipData
ShipAngle:
	dc.w	$19a0

*----------------------------------------------------------------------------
* Not used! Sway the window with the ship from side to side and up and down,
* with scroll, ddfstrt and the wait lines. Call it once a frame if you want to
* see it.
*----------------------------------------------------------------------------
ShipSway:
	addi.w	#114,ShipAngle
	andi.w	#$1ffe,ShipAngle
	lea	Cosine,a0
	move.w	ShipAngle,d1
	move.w	0(a0,d1.w),d1			; x: +-64 pixels
	asr.w	#8,d1
	move.w	d1,d0
	andi.b	#$f,d1
	move.b	d1,d2				; scroll value in both nibbles
	lsl.b	#4,d1
	add.b	d2,d1
	move.b	d1,ShipScroll
	lsr.w	#4,d0				; words
	lsl.w	#3,d0
	addi.w	#104,d0
	move.w	d0,ShipDdfStrt
	addi.w	#64,d0
	move.w	d0,ShipDdfStop
	move.w	ShipAngle,d1			; y: 1/4 circle behind
	subi.w	#$800,d1
	andi.w	#$1ffe,d1
	move.w	0(a0,d1.w),d0
	asr.w	#8,d0				; +-16 lines
	asr.w	#2,d0
	addi.b	#$9c,d0
	move.b	d0,ShipTop
	addi.b	#80,d0
	move.b	d0,ShipBottom
	rts
ShipCop:
	dc.w	$7407,$fffe			; wait line 116
	dc.w	COLOR00,$0000
	dc.w	BPLCON0,$0200			; 0 bitplanes
	dc.w	DIWSTRT,$8481
	dc.w	DIWSTOP,$2cc1
	dc.w	BPLCON2,$0000
	dc.w	BPLCON1
	dc.b	$00
ShipScroll:
	dc.b	$00
	dc.w	DDFSTRT
ShipDdfStrt:
	dc.w	$0068
	dc.w	DDFSTOP
ShipDdfStop:
	dc.w	$00a8
	dc.w	BPL1MOD,$0000
	dc.w	BPL2MOD,$0000
	dc.w	COLOR01
ShipCols:
	dc.w	$0000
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
	dc.w	BPL1PTH,$0007
	dc.w	BPL2PTH,$0007
	dc.w	BPL3PTH,$0007
	dc.w	BPL4PTH,$0007
	dc.w	BPL1PTL
ShipPl1:
	dc.w	$d300
	dc.w	BPL2PTL
ShipPl2:
	dc.w	$d8a0
	dc.w	BPL3PTL
ShipPl3:
	dc.w	$de40
	dc.w	BPL4PTL
ShipPl4:
	dc.w	$e3e0
ShipTop:
	dc.w	$9c01,$fffe			; wait line 156
	dc.w	BPLCON0,$4200			; 4 bitplanes
ShipBottom:
	dc.w	$ec01,$fffe			; wait line 236
	dc.w	BPLCON0,$0200			; 0 bitplanes
	dc.w	$ffe1,$fffe			; wait line 255
	dc.w	COPJMP1,$0000
ShipScreen:
	dc.l	ShipScr+$1680
	dc.w	$0007
ShipScrLo2:
	dc.w	$d300
