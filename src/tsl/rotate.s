*----------------------------------------------------------------------
* rotate.s - copy, rotate and move
*----------------------------------------------------------------------

*----------------------------------------------------------------------------
* Copy and fill in one blit. Only the smallest box around the object, old
* and new together.
*----------------------------------------------------------------------------
TslCopy:
	move.w	TslMaxX,d0			; biggest x..
	cmp.w	TslMaxX2,d0
	bmi.s	.skip
	move.w	d0,TslMaxX2
.skip
	move.w	TslMinX,d0			; smallest x..
	cmp.w	TslMinX2,d0
	bpl.s	.skip2
	move.w	d0,TslMinX2
.skip2
	move.w	TslMaxY,d0			; biggest y..
	cmp.w	TslMaxY2,d0
	bmi.s	.skip3
	move.w	d0,TslMaxY2
.skip3
	move.w	TslMinY,d0			; smallest y of the two boxes
	cmp.w	TslMinY2,d0
	bpl.s	.skip4
	move.w	d0,TslMinY2
.skip4
	move.w	TslMaxX2,d0
	move.w	TslMinX2,d1
	move.w	TslMaxY2,d2
	move.w	TslMinY2,d3
	lea	TslWork,a0
	move.l	TslScr,a1
	move.l	TslMulPtr,a2
	sub.w	d2,d3				; height * planes
	neg.w	d3
	lsl.w	#6,d3
	muls.w	TslPlanes,d3
	addq.w	#1,d2				; from the last line
	lsl.w	#1,d2
	clr.l	d4
	move.w	0(a2,d2.w),d4
	add.l	d4,a0
	add.l	d4,a1
	sub.w	d0,d1				; width
	neg.w	d1
	lsr.w	#3,d0
	subi.w	#48,d0
	add.w	d0,a0
	add.w	d0,a1
	addi.w	#32,d1
	lsr.w	#4,d1
	add.w	d1,d3
	move.w	#48,d4
	lsl.b	#1,d1
	sub.w	d1,d4
.loop
	btst.b	#14,DMACONR(a6)
	bne.w	.loop
	move.l	#$9f00012,BLTCON0(a6)		; D=A, exclusive fill, descending
	move.l	#$ffffffff,BLTAFWM(a6)
	move.l	a0,BLTAPT(a6)
	move.l	a1,BLTDPT(a6)
	move.w	d4,BLTAMOD(a6)
	move.w	d4,BLTDMOD(a6)
	move.w	d3,BLTSIZE(a6)
	rts

*----------------------------------------------------------------------------
* Rotate all points and find the box around them.
*----------------------------------------------------------------------------
TslRotate:
	lea	TslMaxX,a3
	move.l	8(a3),$10(a3)			; remember the 2 old boxes
	move.l	$c(a3),$14(a3)
	move.l	(a3),8(a3)
	move.l	4(a3),$c(a3)
	move.l	#$b000b0,(a3)			; middle of the screen
	clr.l	4(a3)
	move.l	TslPtsPtr,a0
	lea	TslPoints,a1
	lea	TslSinCos,a2
	move.w	(a0)+,d7

TslRotate2:
	movem.w	(a0)+,d0-d2			; around y
TslAngY	equ	*+4				; patched by the program
	movem.w	$800(a2),d3-d4
	move.w	d0,d6
	move.w	d2,d5
	muls.w	d3,d2
	muls.w	d4,d0
	sub.l	d2,d0
	asr.l	#8,d0
	muls.w	d3,d6
	muls.w	d4,d5
	add.l	d6,d5
TslAngZ	equ	*+4				; patched by the program
	movem.w	0(a2),d3-d4			; around z
	move.w	d0,d2
	move.w	d1,d6
	muls.w	d3,d1
	muls.w	d4,d0
	sub.l	d1,d0
	muls.w	d3,d2
	muls.w	d4,d6
	add.l	d2,d6
	lsl.l	#3,d0				; 3 bits below the dot
	lsl.l	#3,d6
	asr.l	#8,d5
TslDist	equ	*+2				; patched by the program
	addi.w	#2000,d5			; perspective
	divs.w	d5,d0
	divs.w	d5,d6
TslMidX	equ	*+2				; patched by the program
	addi.w	#$580,d0
TslMidY	equ	*+2				; patched by the program
	addi.w	#0,d6
	move.w	d0,(a1)+
	move.w	d6,(a1)+
	asr.w	#3,d0				; compare with the box
	asr.w	#3,d6
	cmp.w	(a3),d0
	bmi.w	.skip
	move.w	d0,(a3)
	bra.w	.skip2
.skip
	cmp.w	2(a3),d0
	bpl.w	.skip2
	move.w	d0,2(a3)
.skip2
	cmp.w	4(a3),d6			; y
	bmi.w	.skip3
	move.w	d6,4(a3)
	bra.w	.skip4
.skip3
	cmp.w	6(a3),d6
	bpl.w	.skip4
	move.w	d6,6(a3)
.skip4
	dbf	d7,TslRotate2
	cmpi.w	#$160,(a3)			; box may not be bigger than the screen
	bmi.w	.skip5
	move.w	#$15f,(a3)
.skip5
	tst.w	2(a3)
	bpl.w	.skip6
	clr.w	2(a3)
.skip6
	cmpi.w	#128,4(a3)
	bmi.w	.skip7
	move.w	#127,4(a3)
.skip7
	cmpi.w	#-128,6(a3)
	bpl.w	TslSpeed
	move.w	#-128,6(a3)

TslSpeed:
TslSpdY	equ	*+2				; patched by the program
	addi.w	#0,TslAngY
TslSpdZ	equ	*+2				; patched by the program
	addi.w	#0,TslAngZ
	andi.w	#$ffc,TslAngY
	andi.w	#$ffc,TslAngZ
	sub.w	TslDist,d5			; distance
	asr.w	#3,d5
	add.w	d5,TslDist
	rts

*----------------------------------------------------------------------------
* The camera follows the last point of the object: 1/8 of the way for every
* picture. TslMoves can move that point.
*----------------------------------------------------------------------------
TslFollow:
	movem.w	TslCentre,d0/d6
	sub.w	TslMidX,d0
	sub.w	TslMidY,d6
	asr.w	#3,d0				; 1/8 of the way
	asr.w	#3,d6
	add.w	d0,TslMidX
	add.w	d6,TslMidY
	rts
TslTimer:
	dc.w	$0001

TslMove:
	subq.w	#1,TslTimer
	bne.w	.skip
	move.l	TslMovePtr,a0
	move.w	(a0)+,TslSpdY			; new speeds
	move.w	(a0)+,TslSpdZ
	move.l	(a0)+,TslCamera			; new place for the camera to look at
	move.w	(a0)+,TslCameraZ
	move.w	(a0)+,TslTimer
	move.l	a0,TslMovePtr
.skip
	rts

*----------------------------------------------------------------------------
* Nobody calls this: start the movements from the beginning.
*----------------------------------------------------------------------------
TslMoveReset:
	move.l	#TslMoves,TslMovePtr
	rts
TslMovePtr:
	dc.l	TslMoves

*----------------------------------------------------------------------------
* speed y,z, camera point x,y,z, frames
*----------------------------------------------------------------------------
TslMoves:
	dc.w	48,-24,0,0,0,145
	dc.w	54,-20,-340,0,0,260
	dc.w	0,-40,0,0,-1050,86
	dc.w	0,-40,0,0,-1050,16
	dc.w	0,0,0,0,0,0
TslOctants:
	dc.b	$0f,$0b,$07,$03,$1f,$17,$1b,$13
TslPtsPtr:
	dc.l	$00000000
TslPolyPtr:
	dc.l	$00000000
TslNew:						; end of the lists, they grow downwards
	dc.l	TslBuf1
TslNew2:
	dc.l	TslBuf2
TslOld:
	dc.l	TslBuf1
TslOld2:
	dc.l	TslBuf2
TslMaxX:
	dc.w	$00b0
TslMinX:
	dc.w	$00b0
TslMaxY:
	dc.w	$0002
TslMinY:
	dc.w	$fffe
	dc.w	$00b0,$00b0,$0002,$fffe		; the box before
TslMaxX2:					; and the one before that
	dc.w	$00b0
TslMinX2:
	dc.w	$00b0
TslMaxY2:
	dc.w	$0002
TslMinY2:
	dc.w	$fffe
TslScr:
	dc.l	TslScr1
TslScrB:
	dc.l	TslScr2
TslModulo:
	dc.w	$0000
TslPlanes:
	dc.w	$0000
TslMulPtr:
	dc.l	$00000000
TslObject:
	dc.l	$00000000
