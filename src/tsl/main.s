*----------------------------------------------------------------------
* main.s - start and main loop
*----------------------------------------------------------------------

TslPart:
	move.l	a0,MusicPtr			; a0 = music player
	lea	CUSTOM,a6
	move.w	#$400,DMACON(a6)		; blitter nasty off
	move.l	#TslCop,COP1LC(a6)
	move.w	d0,COPJMP1(a6)
	lea	Mul192Neg,a3
	clr.l	d3				; y*192
	move.w	#$100,d4
.loop
	move.w	d3,(a3)+
	addi.w	#192,d3
	dbf	d4,.loop
	move.l	#TslWork,BLTDPT(a6)		; clear 512 lines of 48 words
	clr.w	BLTDMOD(a6)
	move.l	#$1000000,BLTCON0(a6)		; channels D, D=0 (clear)
	move.w	#$9000,BLTSIZE(a6)		; 576 lines x 64 words
.loop2
	btst.b	#14,DMACONR(a6)
	bne.w	.loop2
	move.w	#$9000,BLTSIZE(a6)		; 576 lines x 64 words
.loop3
	btst.b	#14,DMACONR(a6)
	bne.w	.loop3
	bsr.w	TslSwap				; swap screens
	move.w	#$1fff,INTENA(a6)		; interrupt for the music only
	move.l	$6c,TslOldIrq
	move.l	#TslIrq,$6c
	move.w	#$8020,INTENA(a6)		; enable VERTB
.loop4
	cmpi.b	#$38,VHPOSR(a6)			; wait for line 312
	bne.s	.loop4
	tst.b	5(a6)
	beq.s	.loop4
	lea	TslObj,a0
	bsr.w	TslInit				; go
	move.l	TslOldIrq,$6c			; back to the old interrupt
	move.w	#$81a0,DMACON(a6)		; enable SPRITE+COPPER+BITPLANE

TslRts:
	rts

TslIrq:
	btst.b	#5,CUSTOM+INTREQR+1
	beq.s	TslIrqBlit
	movem.l	d0-d7/a0-a6,-(sp)
MusicPtr	equ	*+2			; patched by the program
	jsr	TslRts
	addq.b	#1,TslFrame			; count frames
	move.w	#$20,CUSTOM+INTREQ		; clear requests VERTB
	movem.l	(sp)+,d0-d7/a0-a6
	rte

TslIrqBlit:
	move.w	d0,TslD0
	move.w	CUSTOM+INTREQR,d0
	andi.w	#$50,d0
	move.w	d0,CUSTOM+INTREQ
	move.w	TslD0,d0
	rte
TslD0:
	dc.w	$0000
TslFrame:
	dc.b	$00
	dc.b	$00
	dc.w	$0000,$0000,$0000,$0000		; not used
TslOldIrq:					; OOPS: a long is saved here. The 1 plane line in the table is lost
	dc.w	$0000

*----------------------------------------------------------------------------
* For 1 to 5 bitplanes: colours-1 and bplcon0, modulo, pointer to y*n. Only
* 4 planes are used in the demo.
*----------------------------------------------------------------------------
PlaneTab:
	dc.w	$0000,$0000
	dc.l	$00000000
	dc.w	$0400,$0030
	dc.l	Mul192
	dc.w	$3402,$0060
	dc.l	Mul192
	dc.w	$6406,$0090
	dc.l	Mul192
	dc.w	$940e,$00c0
	dc.l	Mul192

TslInit:
	move.l	a0,TslObject
	move.w	(a0)+,d4
	move.w	(a0)+,d1			; number of planes
	move.w	d1,TslPlanes
	lea	PlaneTab,a1
	move.b	d1,d2
	lsl.w	#4,d2
	addq.w	#2,d2
	move.b	d2,TslCon0
	lsl.w	#3,d1				; look in the table
	clr.w	d0
	move.b	0(a1,d1.w),d0			; modulo of both sides
	move.b	d0,TslMod1
	move.b	d0,TslMod2
	move.b	1(a1,d1.w),d0
	move.w	2(a1,d1.w),TslModulo
	move.l	4(a1,d1.w),TslMulPtr
	lea	TslCols,a1
.loop
	move.w	(a0)+,(a1)			; colours
	add.w	#4,a1
	dbf	d0,.loop
	tst.w	d4				; type 0 = polygons, there is no other
	beq.w	TslStart
	rts

TslSwap:
	move.l	TslScrB,d0
	move.l	TslScr,TslScrB
	move.l	d0,TslScr
	move.w	d0,TslPl1Lo			; 4 planes, 48 bytes between them
	addi.w	#48,d0
	move.w	d0,TslPl2Lo
	addi.w	#48,d0
	move.w	d0,TslPl3Lo
	addi.w	#48,d0
	move.w	d0,TslPl4Lo
	swap	d0
	move.w	d0,TslPl1Hi
	move.w	d0,TslPl2Hi
	move.w	d0,TslPl3Hi
	move.w	d0,TslPl4Hi
	rts

*----------------------------------------------------------------------------
* Find the edges of the object. An edge used by two polygons is drawn only
* once, with both colours exclusive ored.
*----------------------------------------------------------------------------
TslStart:
	move.l	a0,TslPtsPtr
	move.w	(a0)+,d0
	addq.w	#1,d0
	muls.w	#6,d0
	add.w	d0,a0
	move.l	a0,TslPolyPtr
	move.w	(a0)+,d6
	lea	TslEdgeList,a2			; lists
	lea	TslEdges,a1

TslStart2:
	move.w	(a0)+,d7			; corners
	lsr.w	#4,d7
	andi.w	#$1ff,d7
	move.l	(a0)+,d0
.loop
	move.l	(a0)+,d1			; next edge
	move.l	d1,d2
	cmp.l	d0,d1				; smallest pointer first
	bpl.s	.skip
	exg	d0,d1
.skip
	move.l	a1,a3
.loop2
	cmp.l	#TslEdges,a3			; have we got it?
	beq.s	.skip3
	subq.w	#2,a3
	cmp.l	-(a3),d1
	bne.s	.skip2
	cmp.l	-(a3),d0
	beq.s	.skip4
	bra.s	.loop2
.skip2
	subq.w	#4,a3
	bra.s	.loop2
.skip3
	move.l	d0,(a1)+			; no: new edge
	move.l	d1,(a1)+
	move.l	a1,(a2)
	addq.l	#1,(a2)+			; +1: low byte of the colour word
	clr.w	(a1)+
	bra.s	.skip5
.skip4
	move.l	a3,(a2)				; yes
	addi.l	#9,(a2)+
.skip5
	move.l	d2,d0
	dbf	d7,.loop
	dbf	d6,TslStart2
	move.l	#0,(a1)+			; end of list
	clr.b	TslFrame

TslWait:
	cmpi.b	#1,TslFrame			; not too fast: wait for 2 frames
	bne.s	TslWait

TslLoop:
	cmpi.b	#2,TslFrame
	bne.w	TslLoop
	clr.b	TslFrame
	bsr.w	TslFlash			; flash
	bsr.w	TslCopy				; copy and fill
	bsr.w	TslSwap				; swap
	bsr.w	TslRotate			; rotate
	bsr.w	TslHidden			; hidden surfaces
	bsr.w	TslColour			; colour of the edges
	bsr.w	TslClip				; clip
	bsr.w	TslErase			; remove old lines
	bsr.w	TslDraw				; draw new
	bsr.w	TslFollow			; follow the centre
	bsr.w	TslMove				; next movement?
	bsr.w	TslFlash			; flash once more
	btst.b	#6,CIAAPRA			; left mouse button = skip this part
	beq.w	.skip
	cmpi.l	#FlashCols,FlashPtr		; the colour list has started from the beginning?
	bne.w	TslWait
	subi.w	#1,TslRounds			; 12 times and we are ready
	bne.w	TslLoop
.skip
	rts
TslRounds:
	dc.w	$000c
