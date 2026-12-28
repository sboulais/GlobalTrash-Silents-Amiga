*----------------------------------------------------------------------
* lines.s - hidden surfaces, clip and lines
*----------------------------------------------------------------------

TslHidden:
	move.l	TslPolyPtr,a2
	move.w	(a2)+,d7

TslHidden2:
	move.w	(a2)+,d0
	move.l	(a2)+,a1			; 3 corners
	movem.w	0(a1),d1-d2
	move.l	(a2)+,a1
	movem.w	0(a1),d3-d4
	move.l	(a2)+,a1
	movem.w	0(a1),d5-d6
	sub.w	d1,d3				; 2 vectors
	sub.w	d2,d4
	sub.w	d1,d5
	sub.w	d2,d6
	muls.w	d3,d6				; cross
	muls.w	d4,d5
TslSide	equ	*+2				; patched by the program
	move.w	#1,a0
	sub.l	d6,d5
	bmi.s	TslBack
	btst.b	#14,-$e(a2)			; visible from the front?
	beq.w	.skip
	bset.b	#15,-$e(a2)			; bit 15 = draw it
.skip
	lsr.w	#2,d0				; next polygon
	andi.w	#$7fc,d0
	subi.w	#4,d0
	add.w	d0,a2
	dbf	d7,TslHidden2
	move.w	a0,TslSideCol
	rts

TslBack:
	move.w	#0,a0
	btst.b	#13,-$e(a2)			; visible from behind?
	beq.w	.skip
	bset.b	#15,-$e(a2)
.skip
	lsr.w	#2,d0
	andi.w	#$7fc,d0
	subi.w	#4,d0
	add.w	d0,a2
	dbf	d7,TslHidden2
	move.w	a0,TslSideCol
	rts
TslSideCol:					; written here, but nobody reads it
	dc.w	$0eef

*----------------------------------------------------------------------------
* Clip the edges and store blitter values for them.
*----------------------------------------------------------------------------
TslClip:
	move.l	TslOld2,a5			; swap the 2 lists
	move.l	TslOld,TslOld2
	move.l	a5,TslOld
	move.l	TslNew,TslNew2
	lea	TslEdges,a0
	lea	TslOctants,a3
	move.l	TslMulPtr,a4

TslNextEdge:
	movem.l	(a0)+,a1-a2
	cmp.l	#0,a1				; end of list?
	beq.w	TslClipEnd
	move.w	(a0)+,d7			; no colour = don't draw
	beq.s	TslNextEdge
	clr.b	-1(a0)				; clear the colour for the next frame
	movem.w	(a1),d0-d1
	movem.w	(a2),d2-d3
	asr.w	#3,d0				; now 1/1 pixels
	asr.w	#3,d1
	asr.w	#3,d2
	asr.w	#3,d3
	tst.w	d0				; left
	bpl.w	.skip
	tst.w	d2
	bmi.w	TslLineEnd
	clr.w	d4
	sub.w	d0,d4
	move.w	d3,d5
	sub.w	d1,d5
	muls.w	d5,d4
	move.w	d2,d5
	sub.w	d0,d5
	divs.w	d5,d4
	add.w	d4,d1
	clr.w	d0
	bra.w	.skip2
.skip
	tst.w	d2
	bpl.w	.skip2
	clr.w	d4
	sub.w	d2,d4
	move.w	d1,d5
	sub.w	d3,d5
	muls.w	d5,d4
	move.w	d0,d5
	sub.w	d2,d5
	divs.w	d5,d4
	add.w	d4,d3
	clr.w	d2
.skip2
	cmpi.w	#-128,d1			; top
	bpl.w	.skip3
	cmpi.w	#-128,d3
	bmi.w	TslLineEnd
	move.w	#-128,d4
	sub.w	d1,d4
	move.w	d2,d5
	sub.w	d0,d5
	muls.w	d5,d4
	move.w	d3,d5
	sub.w	d1,d5
	divs.w	d5,d4
	add.w	d4,d0
	move.w	#-128,d1
	bra.w	.skip4
.skip3
	cmpi.w	#-128,d3
	bpl.w	.skip4
	move.w	#-128,d4
	sub.w	d3,d4
	move.w	d0,d5
	sub.w	d2,d5
	muls.w	d5,d4
	move.w	d1,d5
	sub.w	d3,d5
	divs.w	d5,d4
	add.w	d4,d2
	clr.w	d3
	move.w	#-128,d3
.skip4
	cmpi.w	#127,d1				; bottom
	bmi.w	.skip5
	cmpi.w	#127,d3
	bpl.w	TslLineEnd
	move.w	d1,d4
	subi.w	#127,d4
	move.w	d2,d5
	sub.w	d0,d5
	muls.w	d5,d4
	move.w	d3,d5
	sub.w	d1,d5
	divs.w	d5,d4
	sub.w	d4,d0
	move.w	#127,d1
	bra.w	.skip6
.skip5
	cmpi.w	#127,d3
	bmi.w	.skip6
	move.w	d3,d4
	subi.w	#127,d4
	move.w	d0,d5
	sub.w	d2,d5
	muls.w	d5,d4
	move.w	d1,d5
	sub.w	d3,d5
	divs.w	d5,d4
	sub.w	d4,d2
	clr.w	d3
	move.w	#127,d3
.skip6
	cmpi.w	#$15f,d0			; right
	bmi.w	.skip7
	cmpi.w	#$15f,d2
	bpl.w	TslRight
	move.w	d0,d4				; the part outside becomes a line in the border, or the fill leaks
	subi.w	#$15f,d4
	move.w	d3,d5
	sub.w	d1,d5
	muls.w	d5,d4
	move.w	d2,d5
	sub.w	d0,d5
	divs.w	d5,d4
	movem.w	d0-d1,-(sp)
	sub.w	d4,d1
	move.w	#$15f,d0
	movem.w	d0-d1,-(sp)
	bsr.w	TslLine
	movem.w	(sp)+,d0-d3
	move.w	#$15f,d2
	bra.w	TslDoLine
.skip7
	cmpi.w	#$15f,d2
	bmi.w	TslDoLine
	move.w	d2,d4
	subi.w	#$15f,d4
	move.w	d1,d5
	sub.w	d3,d5
	muls.w	d5,d4
	move.w	d0,d5
	sub.w	d2,d5
	divs.w	d5,d4
	movem.w	d2-d3,-(sp)
	sub.w	d4,d3
	move.w	#$15f,d2
	movem.w	d2-d3,-(sp)
	bsr.w	TslLine
	movem.w	(sp)+,d0-d3
	move.w	#$15f,d2

TslDoLine:
	bsr.s	TslLine

TslLineEnd:
	bra.w	TslNextEdge

TslRight:
	move.w	#$15f,d0
	move.w	#$15f,d2
	bra.w	TslDoLine

TslClipEnd:
	move.l	a5,TslNew
	rts

TslNoLine:
	rts

TslLine:
	cmp.w	d1,d3				; horizontal: not for fill
	beq.s	TslNoLine
	bmi.s	.skip
	exg	d0,d2
	exg	d1,d3
.skip
	addq.w	#1,d3				; one line shorter
	clr.w	d4				; find octant
	sub.w	d1,d3
	bge.s	.skip2
	neg.w	d3
	bra.s	.skip3
.skip2
	bset.l	#0,d4
.skip3
	sub.w	d0,d2
	bge.s	.skip4
	neg.w	d2
	bra.s	.skip5
.skip4
	bset.l	#1,d4
.skip5
	cmp.w	d3,d2
	bge.s	.skip6
	exg	d2,d3
	bra.s	.skip7
.skip6
	bset.l	#2,d4
.skip7
	clr.w	d5				; shift and minterm: exclusive or
	ror.w	#4,d0
	ori.w	#$b00,d0
	move.b	d0,d5
	move.b	#90,d0
	lsl.w	#1,d5				; address
	lsl.w	#1,d1
	move.w	0(a4,d1.w),d1
	andi.l	#$ffff,d1
	add.w	d5,d1
	addi.l	#TslWork,d1
	move.b	0(a3,d4.w),d4			; octant -> bltcon1
	add.l	d3,d3
	move.l	d3,d5
	sub.w	d2,d5
	bge.s	.skip8
	ori.b	#$40,d4
.skip8
	move.l	d5,d6
	sub.w	d2,d6
	asl.w	#6,d2
	addi.w	#66,d2
	movem.l	d0-d7,-(a5)			; store
	rts

TslErase:
	move.l	TslNew2,a5
	move.l	TslOld2,a4
	bra.s	TslBlit

TslDraw:
	move.l	TslNew,a5
	move.l	TslOld,a4

TslBlit:
	move.w	#$8400,DMACON(a6)		; blitter nasty on while we wait
.wblit
	btst.b	#14,DMACONR(a6)
	bne.s	.wblit
	move.w	#$400,DMACON(a6)		; disable BLITHOG
	move.w	TslModulo,BLTCMOD(a6)		; the same for all lines
	move.w	TslModulo,BLTDMOD(a6)
	move.w	#$8000,BLTADAT(a6)
	move.w	#$ffff,BLTAFWM(a6)
	move.w	#$ffff,BLTBDAT(a6)
	bra.w	TslBlitEnd

TslNextBlit:
	movem.l	(a5)+,d0-d7
.wblit
	btst.b	#14,DMACONR(a6)
	bne.s	.wblit
	move.w	d3,BLTBMOD(a6)
	move.w	d6,BLTAMOD(a6)
	btst.l	#0,d7				; plane 1
	beq.s	.skip
	move.w	d4,BLTCON1(a6)
	move.w	d0,BLTCON0(a6)
	move.l	d1,BLTCPT(a6)
	move.l	d5,BLTAPT(a6)
	move.l	d1,BLTDPT(a6)
	move.w	d2,BLTSIZE(a6)
.skip
	addi.l	#48,d1				; plane 2
	btst.l	#1,d7
	beq.s	.skip2
.wblit2
	btst.b	#14,DMACONR(a6)
	bne.s	.wblit2
	move.l	d5,BLTAPT(a6)
	move.w	d4,BLTCON1(a6)
	move.w	d0,BLTCON0(a6)
	move.l	d1,BLTCPT(a6)
	move.l	d1,BLTDPT(a6)
	move.w	d2,BLTSIZE(a6)
.skip2
	addi.l	#48,d1				; plane 3
	btst.l	#2,d7
	beq.s	.skip3
.wblit3
	btst.b	#14,DMACONR(a6)
	bne.s	.wblit3
	move.l	d5,BLTAPT(a6)
	move.w	d4,BLTCON1(a6)
	move.w	d0,BLTCON0(a6)
	move.l	d1,BLTCPT(a6)
	move.l	d1,BLTDPT(a6)
	move.w	d2,BLTSIZE(a6)
.skip3
	addi.l	#48,d1				; plane 4
	btst.l	#3,d7
	beq.s	TslBlitEnd
.wblit4
	btst.b	#14,DMACONR(a6)
	bne.s	.wblit4
	move.l	d5,BLTAPT(a6)
	move.w	d4,BLTCON1(a6)
	move.w	d0,BLTCON0(a6)
	move.l	d1,BLTCPT(a6)
	move.l	d1,BLTDPT(a6)
	move.w	d2,BLTSIZE(a6)

TslBlitEnd:
	cmp.l	a4,a5
	bne.w	TslNextBlit
	rts

TslSkipPoly:
	lsr.w	#2,d7
	andi.w	#$7fc,d7
	addq.w	#4,d7
	add.w	d7,a2
	addq.w	#4,d7
	add.w	d7,a1
	dbf	d4,TslColour2
	rts

*----------------------------------------------------------------------------
* All edges of a visible polygon get its colour, with exclusive or.
*----------------------------------------------------------------------------
TslColour:
	move.l	TslPolyPtr,a1
	lea	TslEdgeList,a2
	move.w	(a1)+,d4
	clr.l	d5

TslColour2:
	move.w	(a1)+,d7
	bpl.s	TslSkipPoly			; bit 15 set?
	bclr.b	#15,-2(a1)
	move.b	d7,d6
	move.b	d7,d5
	lsr.w	#2,d5
	andi.w	#$7fc,d5
	addq.w	#8,d5
	add.w	d5,a1
	lsr.w	#4,d7
	andi.w	#$1ff,d7
.loop
	move.l	(a2)+,a0
	eor.b	d6,(a0)
	dbf	d7,.loop
	dbf	d4,TslColour2
	rts
