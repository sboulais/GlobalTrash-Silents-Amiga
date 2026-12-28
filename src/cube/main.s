*----------------------------------------------------------------------
* main.s - start and main loop
*----------------------------------------------------------------------

CubePart:
	lea	CubeCopList,a0
	move.w	#127,d7				; 128 lines
	move.l	#$6c01fffe,d0			; first line $6c
.loop
	move.l	d0,(a0)+
	move.l	#$e00004,(a0)+			; both bitplanes..
	move.l	#$e24000,(a0)+
	move.l	#$e40004,(a0)+
	move.l	#$e64000,(a0)+
	move.l	#$1820000,(a0)+			; ..and 3 colours on every line
	move.l	#$1840000,(a0)+
	move.l	#$1860000,(a0)+
	addi.l	#$1000000,d0
	dbf	d7,.loop
	move.l	#-2,(a0)+
	lea	ColRing,a0			; black, all 57
	move.w	#56,d7
.loop2
	clr.w	(a0)+
	clr.l	(a0)+
	dbf	d7,.loop2
	lea	CubeSinCos,a0			; make the second half of the sine..
	clr.w	d0
	move.w	#$800,d1
	move.w	#$7ff,d7
.loop3
	move.w	0(a0,d0.w),d2			; ..(the table in the file is complete already)
	neg.w	d2
	move.w	d2,0(a0,d1.w)
	addq.w	#2,d0
	addq.w	#2,d1
	andi.w	#$ffe,d0
	andi.w	#$ffe,d1
	dbf	d7,.loop3
	lea	ColRingEnd,a1			; y*96
	clr.l	d1
	move.w	#127,d4
.loop4
	move.w	d1,(a1)+
	addi.w	#96,d1
	dbf	d4,.loop4
	lea	WorkScr,a0			; clear the work screen
	move.w	#$bff,d7
.loop5
	clr.l	(a0)+
	dbf	d7,.loop5
	bsr.w	NextPicture
	lea	CUSTOM,a6			; go
	move.l	#CubeCop,COP1LC(a6)
	lea	CubeObj,a0
	bsr.s	CubeInit
	rts
PlaneTab:					; the same table as in tsl.s, but only for 2 planes
	dc.w	$3402,$0060
	dc.l	Mul96

*----------------------------------------------------------------------------
* Find the edges of the object. Two polygons share an edge, so it must be
* drawn only once: look if we have it already. The colours of the polygons are
* exclusive ored into the edge, and an edge between two sides with
* the same colour disappears.
*----------------------------------------------------------------------------
CubeInit:
	move.l	a0,CubeObject
	move.w	#2,d1
	move.w	d1,CubePlanes			; number of planes
	lea	PlaneTab,a1
	move.b	d1,d2
	lsl.w	#4,d2
	addq.w	#2,d2
	clr.w	d0
	move.b	1(a1),d0
	move.w	2(a1),CubeModulo
	move.l	4(a1),CubeMulPtr
	move.l	a0,CubePoints
	move.w	(a0)+,d0
	addq.w	#1,d0
	muls.w	#6,d0
	add.w	d0,a0
	move.l	a0,CubePolys
	move.w	(a0)+,d6
	lea	EdgeList,a2			; lists
	lea	Edges,a1

CubeInit2:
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
	cmp.l	#Edges,a3			; have we got it?
	beq.s	.skip3
	cmp.l	-(a3),d0
	bne.s	.skip2
	cmp.l	-(a3),d1
	beq.s	.skip4
	subq.w	#2,a3
	bra.s	.loop2
.skip2
	subq.w	#6,a3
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
	dbf	d6,CubeInit2
	move.l	#0,(a1)+			; end of list

CubeLoop:
	cmpi.b	#$2c,VHPOSR(a6)			; wait for line $12c
	bmi.s	CubeLoop
	tst.b	5(a6)
	beq.s	CubeLoop
	bsr.w	CubeCopy			; copy the last cube to the ring, and fill it
	bsr.w	CubeCopper			; make copperlist
	bsr.w	CubeSine			; the two sines
	bsr.w	NextPicture			; next picture in the ring
	bsr.w	CubeRotate			; rotate
	bsr.w	CubeHidden			; hidden surfaces
	bsr.w	CubeColour			; colour of the edges
	bsr.w	CubeClip			; clip
CubeSpdX	equ	*+2			; patched by the program
	addi.w	#0,CubeAngX
CubeSpdY	equ	*+2			; patched by the program
	addi.w	#0,CubeAngY
CubeSpdZ	equ	*+2			; patched by the program
	addi.w	#0,CubeAngZ
CubeSpdDist	equ	*+2			; patched by the program
	addi.w	#0,CubeDist
	andi.w	#$ffc,CubeAngX
	andi.w	#$ffc,CubeAngY
	andi.w	#$ffc,CubeAngZ
	bsr.w	CubeErase			; remove old lines
	bsr.w	CubeDraw			; draw new
	bsr.w	CubeLight			; light
	bsr.s	CubeMove			; next movement?
	tst.w	CubeReady
	beq.w	CubeLoop
	rts
CubeTimer:
	dc.w	$0001
CubeReady:
	dc.w	$0000

CubeMove:
	subi.w	#1,CubeTimer
	bne.s	.skip2
	move.l	CubeMovePtr,a0
	cmpi.w	#$8000,(a0)			; end: tell the main loop
	bne.s	.skip
	move.w	#1,CubeReady
	lea	CubeMoves+14,a0
.skip
	move.w	(a0)+,CubeSpdX
	move.w	(a0)+,CubeSpdY
	move.w	(a0)+,CubeSpdZ
	move.w	(a0)+,CubeSpdDist
	move.w	(a0)+,SineSpd1
	move.w	(a0)+,SineSpd2
	move.w	(a0)+,CubeTimer
	move.l	a0,CubeMovePtr
.skip2
	rts
CubeMovePtr:
	dc.l	CubeMoves

*----------------------------------------------------------------------------
* speed x,y,z, distance, speed of the 2 sines, frames
*----------------------------------------------------------------------------
CubeMoves:
	dc.w	32,16,32,-60,0,0,128
	dc.w	0,24,0,-38,0,0,32
	dc.w	0,24,0,-28,24,-20,64
	dc.w	0,24,0,0,24,-20,64
	dc.w	12,24,16,20,10,14,13
	dc.w	20,24,16,0,10,14,200
	dc.w	20,24,16,60,24,24,220
	dc.w	$8000
SinePos1:
	dc.w	$0800
SinePos2:
	dc.w	$0000

NextPicture:
	move.l	RingPtr,d0
	addi.l	#$1000,d0
	cmpi.l	#RingEnd,d0			; round and round
	bmi.s	.skip
	move.l	#Ring,d0
.skip
	move.l	d0,RingPtr
	move.l	ColPtr,a0
	add.w	#6,a0
	cmp.l	#ColRingEnd,a0
	bne.s	.skip2
	lea	ColRing,a0
.skip2
	move.l	a0,ColPtr
	rts
ColPtr:
	dc.l	ColRing
