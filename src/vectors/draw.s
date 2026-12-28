*----------------------------------------------------------------------
* draw.s - rotate, sort and draw
*----------------------------------------------------------------------

SwapScreens:
	move.l	ScrPtr,d0
	move.l	ScrPtr2,ScrPtr
	move.l	d0,ScrPtr2
	move.w	d0,VecPl1Lo
	addi.w	#$1c92,d0
	move.w	d0,VecPl2Lo
	addi.w	#$1c92,d0
	move.w	d0,VecPl3Lo
	swap	d0
	move.w	d0,VecPl1Hi
	move.w	d0,VecPl2Hi
	move.w	d0,VecPl3Hi
	rts

ClearScreen:
	btst.b	#14,DMACONR(a6)
	bne.s	ClearScreen
	move.l	ScrPtr,a0
	move.l	a0,BLTDPT(a6)
	clr.w	BLTDMOD(a6)
	move.l	#$1000000,BLTCON0(a6)		; channels D, D=0 (clear)
	move.w	#$7757,BLTSIZE(a6)		; 3*159 lines x 23 words
	rts

DrawObject:
	bsr.w	RotateObject
	bsr.w	SortSurfaces
	lea	SurfBuf,a0
	move.w	(a0)+,d7

DrawNext:
	addq.w	#2,a0
	move.l	(a0)+,a1
	move.w	(a1)+,d0			; 0 = polygons
	beq.w	DrawPolys
	cmpi.w	#1,d0				; 1 = lines
	beq.w	DrawLines

DrawNext2:
	dbf	d7,DrawNext
	rts

*----------------------------------------------------------------------------
* Bubble sort of the surfaces, farthest first. $8000 = don't sort this one:
* it stays where it is in the list.
*----------------------------------------------------------------------------
SortSurfaces:
	lea	SurfBuf,a0
	move.w	(a0)+,d0
	beq.w	.skip2
	subq.w	#1,d0
.loop
	clr.w	d1				; swapped something?
	move.w	d0,d7
	move.l	a0,a1
.loop2
	move.w	(a1),d2
	cmpi.w	#$8000,d2
	beq.w	.skip
	cmpi.w	#$8000,6(a1)
	beq.w	.skip
	cmp.w	6(a1),d2
	bpl.w	.skip
	move.l	2(a1),d3
	move.w	6(a1),(a1)			; swap z..
	move.l	8(a1),2(a1)			; ..and pointer
	move.w	d2,6(a1)
	move.l	d3,8(a1)
	move.w	#1,d1
.skip
	addq.w	#6,a1
	dbf	d7,.loop2
	tst.w	d1
	bne.w	.loop
.skip2
	rts
CentreX:
	dc.w	$0000
CentreY:
	dc.w	$0000
CentreZ:
	dc.w	$0000

*----------------------------------------------------------------------------
* Rotate the points of the object, and then the middle of all surfaces.
*----------------------------------------------------------------------------
RotateObject:
	move.l	VecObject,a0
	add.w	#16,a0
	move.l	(a0)+,a3
	lea	PointBuf,a1
	lea	SinCos,a2
	move.w	CentreX,d0			; rotate the centre first and
	move.w	CentreY,d1
	move.w	CentreZ,d2
	bsr.w	RotatePoint
	sub.l	d0,VecPosX			; take it from the position
	sub.l	d6,VecPosY
	ext.l	d5
	sub.l	d5,VecPosZ
	move.w	(a0)+,d7
.loop
	movem.w	(a0)+,d0-d2			; points
	bsr.s	RotatePoint
PosX	equ	*+2				; patched by the program
	addi.l	#0,d0
PosY	equ	*+2				; patched by the program
	addi.l	#0,d6
	ext.l	d5
PosZ	equ	*+2				; patched by the program
	addi.l	#6000,d5
	asr.l	#1,d5
	divs.w	d5,d0				; perspective
	divs.w	d5,d6
	asr.w	#1,d0
	asr.w	#1,d6
	addi.w	#192,d0				; middle of the screen (y=0 is the middle line)
	move.w	d0,(a1)+
	move.w	d6,(a1)+
	dbf	d7,.loop
	move.l	a3,a0
	lea	SurfBuf,a1			; copy the surface list with the new z
	move.w	(a0)+,d7
	move.w	d7,(a1)+
.loop2
	movem.w	(a0)+,d0-d2
	cmpi.w	#$8000,d0
	beq.w	.skip
	bsr.s	RotatePoint
	move.w	d5,(a1)+
	move.l	(a0)+,(a1)+
	dbf	d7,.loop2
	rts
.skip
	move.w	#$8000,(a1)+
	move.l	(a0)+,(a1)+
	dbf	d7,.loop2
	rts

RotatePoint:
AngleX	equ	*+4				; patched by the program
	movem.w	0(a2),d3-d4
	move.w	d2,d5
	move.w	d1,d6
	muls.w	d3,d6				; around x
	muls.w	d4,d2
	sub.l	d6,d2
	asr.l	#8,d2
	muls.w	d3,d5
	muls.w	d4,d1
	add.l	d5,d1
	asr.l	#8,d1
AngleY	equ	*+4				; patched by the program
	movem.w	0(a2),d3-d4
	move.w	d0,d6
	move.w	d2,d5
	muls.w	d3,d2				; around y
	muls.w	d4,d0
	sub.l	d2,d0
	asr.l	#8,d0
	muls.w	d3,d6
	muls.w	d4,d5
	add.l	d6,d5
AngleZ	equ	*+4				; patched by the program
	movem.w	0(a2),d3-d4
	move.w	d0,d2
	move.w	d1,d6
	muls.w	d3,d1				; around z
	muls.w	d4,d0
	sub.l	d1,d0
	muls.w	d3,d2
	muls.w	d4,d6
	add.l	d2,d6
	lsl.l	#2,d0				; ready for the perspective
	lsl.l	#2,d6
	asr.l	#7,d5
	rts

*----------------------------------------------------------------------------
* d0,d1,d2 = x,y,z in, d0,d6,d5 = x,y,z out. 12 muls. Sine and cosine come
* from the same movem.
*----------------------------------------------------------------------------
DrawLines:
	movem.l	d0-d7/a0-a6,-(sp)
	lea	LineOctants,a3
	lea	Mul46,a4
	move.w	(a1)+,d7
	move.w	(a1)+,LineColour		; colour
.loop
	movem.l	(a1)+,a2/a5			; 2 points
	movem.w	(a2),d0-d1
	movem.w	(a5),d2-d3
	bsr.w	Line
	dbf	d7,.loop
	movem.l	(sp)+,d0-d7/a0-a6
	bra.w	DrawNext2
LineColour:
	dc.b	$00
LineColour2:
	dc.b	$00

*----------------------------------------------------------------------------
* Clip and draw a line on all planes. The colour is made with 2 minterms:
* $ca = set, and the same with $0a = clear.
*----------------------------------------------------------------------------
Line:
	cmp.w	d1,d3
	bmi.s	.skip
	exg	d0,d2
	exg	d1,d3
.skip
	tst.w	d0				; left border
	bpl.s	LineTop0
	tst.w	d2
	bmi.w	LineOut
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
	bra.s	LineTop

LineOut:
	rts

LineTop0:
	tst.w	d2
	bpl.s	LineTop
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

LineTop:
	cmpi.w	#-79,d1				; top
	bpl.s	.skip
	cmpi.w	#-79,d3
	bmi.w	LineOut
	move.w	#-79,d4
	sub.w	d1,d4
	move.w	d2,d5
	sub.w	d0,d5
	muls.w	d5,d4
	move.w	d3,d5
	sub.w	d1,d5
	divs.w	d5,d4
	add.w	d4,d0
	move.w	#-79,d1
	bra.s	.skip2
.skip
	cmpi.w	#-79,d3
	bpl.s	.skip2
	move.w	#-79,d4
	sub.w	d3,d4
	move.w	d0,d5
	sub.w	d2,d5
	muls.w	d5,d4
	move.w	d1,d5
	sub.w	d3,d5
	divs.w	d5,d4
	add.w	d4,d2
	move.w	#-79,d3
.skip2
	cmpi.w	#78,d1				; bottom
	bmi.s	.skip3
	cmpi.w	#78,d3
	bpl.w	LineOut
	move.w	d1,d4
	subi.w	#78,d4
	move.w	d2,d5
	sub.w	d0,d5
	muls.w	d5,d4
	move.w	d3,d5
	sub.w	d1,d5
	divs.w	d5,d4
	sub.w	d4,d0
	move.w	#78,d1
	bra.s	.skip4
.skip3
	cmpi.w	#78,d3
	bmi.s	.skip4
	move.w	d3,d4
	subi.w	#78,d4
	move.w	d0,d5
	sub.w	d2,d5
	muls.w	d5,d4
	move.w	d1,d5
	sub.w	d3,d5
	divs.w	d5,d4
	sub.w	d4,d2
	move.w	#78,d3
.skip4
	cmpi.w	#$16f,d0			; right
	bmi.s	.skip5
	cmpi.w	#$16f,d2
	bpl.w	LineOut
	move.w	d0,d4
	subi.w	#$16f,d4
	move.w	d3,d5
	sub.w	d1,d5
	muls.w	d5,d4
	move.w	d2,d5
	sub.w	d0,d5
	divs.w	d5,d4
	sub.w	d4,d1
	move.w	#$16f,d0
	bra.s	.skip6
.skip5
	cmpi.w	#$16f,d2
	bmi.s	.skip6
	move.w	d2,d4
	subi.w	#$16f,d4
	move.w	d1,d5
	sub.w	d3,d5
	muls.w	d5,d4
	move.w	d0,d5
	sub.w	d2,d5
	divs.w	d5,d4
	sub.w	d4,d3
	move.w	#$16f,d2
.skip6
	addq.w	#1,d3				; find the octant
	clr.w	d4
	sub.w	d1,d3
	bge.s	.skip7
	neg.w	d3
	bra.s	.skip8
.skip7
	bset.l	#0,d4
.skip8
	sub.w	d0,d2
	bge.s	.skip9
	neg.w	d2
	bra.s	.skip10
.skip9
	bset.l	#1,d4
.skip10
	cmp.w	d3,d2
	bge.s	.skip11
	exg	d2,d3
	bra.s	.skip12
.skip11
	bset.l	#2,d4
.skip12
	clr.w	d5				; x and shift
	ror.w	#4,d0
	ori.w	#$b00,d0
	move.b	d0,d5
	move.b	#$ca,d0
	lsl.w	#1,d5
	lsl.w	#1,d1
	move.w	0(a4,d1.w),d1			; y*46
	andi.l	#$ffff,d1
	add.w	d5,d1
	add.l	ScrPtr,d1			; screen we draw on
	move.b	0(a3,d4.w),d4
	add.l	d3,d3
	move.l	d3,d5
	sub.w	d2,d5
	bge.s	.skip13
	ori.b	#$40,d4
.skip13
	move.l	d5,d6
	sub.w	d2,d6
	asl.w	#6,d2
	addi.w	#66,d2
	swap	d0
	move.w	d4,d0
.loop
	btst.b	#14,DMACONR(a6)			; first the common registers
	bne.w	.loop
	move.w	#$2e,BLTCMOD(a6)
	move.w	#$2e,BLTDMOD(a6)
	move.w	#$8000,BLTADAT(a6)
	move.w	#$ffff,BLTAFWM(a6)
	move.w	#$ffff,BLTBDAT(a6)
	move.w	d3,BLTBMOD(a6)
	move.w	d6,BLTAMOD(a6)
	move.l	d0,d3
	andi.l	#$ff00ffff,d3
	addi.l	#$80000,d3			; $ca -> $0a.. with the add into the high byte
	move.l	d3,BLTCON0(a6)			; clear..
	btst.b	#0,LineColour2
	beq.s	.skip14
	move.l	d0,BLTCON0(a6)			; ..or set in this plane
.skip14
	move.l	d1,BLTCPT(a6)
	move.l	d5,BLTAPT(a6)
	move.l	d1,BLTDPT(a6)
	move.w	d2,BLTSIZE(a6)
	addi.w	#$1c92,d1			; next plane
.loop2
	btst.b	#14,DMACONR(a6)
	bne.w	.loop2
	move.l	d3,BLTCON0(a6)
	btst.b	#1,LineColour2
	beq.s	.skip15
	move.l	d0,BLTCON0(a6)
.skip15
	move.l	d1,BLTCPT(a6)
	move.l	d5,BLTAPT(a6)
	move.l	d1,BLTDPT(a6)
	move.w	d2,BLTSIZE(a6)
	addi.w	#$1c92,d1
.loop3
	btst.b	#14,DMACONR(a6)
	bne.w	.loop3
	move.l	d3,BLTCON0(a6)
	btst.b	#2,LineColour2
	beq.s	.skip16
	move.l	d0,BLTCON0(a6)
.skip16
	move.l	d1,BLTCPT(a6)
	move.l	d5,BLTAPT(a6)
	move.l	d1,BLTDPT(a6)
	move.w	d2,BLTSIZE(a6)
	rts
LineOctants:
	dc.b	$0d,$09,$05,$01,$1d,$15,$19,$11

*----------------------------------------------------------------------------
* A group of filled polygons.
*----------------------------------------------------------------------------
DrawPolys:
	movem.l	d0-d7/a0-a6,-(sp)
	move.l	a1,PolyPtr
	clr.w	NoPolys
	bsr.w	CheckVisible			; which are visible
	bsr.w	MakeLines			; make line list
	bsr.w	PolySize			; find the size
	bsr.w	EraseLines			; remove old lines
	bsr.w	DrawNewLines			; draw new ones
	tst.w	NoPolys
	bne.s	.skip
	bsr.s	FillPolys			; fill
	bsr.w	CopyPolys			; copy to the screen
.skip
	movem.l	(sp)+,d0-d7/a0-a6
	bra.w	DrawNext2

*----------------------------------------------------------------------------
* Take the bigger area of the new and the old size and fill it with one
* descending blit for each plane.
*----------------------------------------------------------------------------
FillPolys:
	move.w	OldX2,d0
	cmp.w	SizeX2,d0
	bpl.s	.skip
	move.w	SizeX2,OldX2
.skip
	move.w	OldY2,d0			; compare with the last one
	cmp.w	SizeY2,d0
	bpl.s	.skip2
	move.w	SizeY2,OldY2
.skip2
	move.w	SizeX1,d0
	cmp.w	OldX1,d0
	bpl.s	.skip3
	move.w	SizeX1,OldX1
.skip3
	move.w	SizeY1,d0
	cmp.w	OldY1,d0
	bpl.s	.skip4
	move.w	SizeY1,OldY1
.skip4
	move.w	OldY2,d0			; make bltsize
	move.w	d0,d1
	sub.w	OldY1,d0
	addq.w	#1,d0
	lsl.w	#6,d0
	move.w	OldX2,d3
	move.w	d3,d4
	sub.w	OldX1,d3
	lsr.w	#4,d3
	addq.w	#2,d3
	add.w	d3,d0
	lsl.w	#1,d3				; modulo
	move.w	#46,d2
	sub.w	d3,d2
	lsr.w	#3,d4
	lea	WorkScr,a0
	lea	FillScr,a1
	lea	Mul46,a2
	lsl.w	#1,d1
	move.w	0(a2,d1.w),d1			; y*46
	add.w	d4,d1
	add.w	d1,a0
	add.w	d1,a1
	movem.l	d0-d2,FillSave			; not used
.loop
	btst.b	#14,DMACONR(a6)
	bne.w	.loop
	move.l	#$9f00012,BLTCON0(a6)		; copy with fill, descending
	move.l	#$ffffffff,BLTAFWM(a6)
	move.w	d2,BLTAMOD(a6)
	move.w	d2,BLTDMOD(a6)
	move.l	a0,BLTAPT(a6)
	move.l	a1,BLTDPT(a6)
	move.w	d0,BLTSIZE(a6)
	add.w	#$1c92,a0
	add.w	#$1c92,a1
.loop2
	btst.b	#14,DMACONR(a6)
	bne.w	.loop2
	move.l	a0,BLTAPT(a6)
	move.l	a1,BLTDPT(a6)
	move.w	d0,BLTSIZE(a6)
	add.w	#$1c92,a0
	add.w	#$1c92,a1
.loop3
	btst.b	#14,DMACONR(a6)
	bne.w	.loop3
	move.l	a0,BLTAPT(a6)
	move.l	a1,BLTDPT(a6)
	move.w	d0,BLTSIZE(a6)
	add.w	#$1c92,a1
.loop4
	btst.b	#14,DMACONR(a6)
	bne.w	.loop4
	move.l	#$ffe0002,BLTCON0(a6)		; mask = plane 1 or 2 or 3
	move.l	#$ffffffff,BLTAFWM(a6)
	move.w	d2,BLTCMOD(a6)
	move.w	d2,BLTBMOD(a6)
	move.l	a1,BLTDPT(a6)
	sub.w	#$1c92,a1
	move.l	a1,BLTAPT(a6)
	sub.w	#$1c92,a1
	move.l	a1,BLTBPT(a6)
	sub.w	#$1c92,a1
	move.l	a1,BLTCPT(a6)
	move.w	d0,BLTSIZE(a6)
	rts
FillSave:
	ds.w	6

*----------------------------------------------------------------------------
* Cookie cut the 3 planes to the screen.
*----------------------------------------------------------------------------
CopyPolys:
	move.w	OldY2,d0
	move.w	d0,d1
	sub.w	OldY1,d0
	addq.w	#1,d0
	lsl.w	#6,d0
	move.w	OldX2,d3
	move.w	d3,d4
	sub.w	OldX1,d3
	lsr.w	#4,d3
	addq.w	#2,d3
	add.w	d3,d0
	lsl.w	#1,d3
	move.w	#46,d2
	sub.w	d3,d2
	lsr.w	#3,d4
	lea	Mul46,a2
	lsl.w	#1,d1
	move.w	0(a2,d1.w),d1
	add.w	d4,d1
	move.l	ScrPtr,a0
	lea	FillMask,a1
	lea	FillScr,a2
	add.w	d1,a0
	add.w	d1,a1
	add.w	d1,a2
	bsr.s	.skip
	add.w	#$1c92,a0
	add.w	#$1c92,a2
	bsr.s	.skip
	add.w	#$1c92,a0
	add.w	#$1c92,a2
.skip
	btst.b	#14,DMACONR(a6)
	bne.w	.skip
	move.l	#$fe20002,BLTCON0(a6)		; D=AB OR (NOT B)C
	move.l	#$ffffffff,BLTAFWM(a6)
	move.l	a0,BLTCPT(a6)
	move.l	a1,BLTBPT(a6)
	move.l	a2,BLTAPT(a6)
	move.l	a0,BLTDPT(a6)
	move.w	d2,BLTCMOD(a6)
	move.w	d2,BLTBMOD(a6)
	move.w	d2,BLTAMOD(a6)
	move.w	d2,BLTDMOD(a6)
	move.w	d0,BLTSIZE(a6)
	rts

CheckVisible:
	move.l	a1,a2
	move.w	(a2)+,d7

CheckNext:
	bclr.b	#15,(a2)			; not visible
	move.w	(a2)+,d0
	move.l	(a2)+,a3
	movem.w	0(a3),d1-d2			; 3 corners
	move.l	(a2)+,a3
	movem.w	0(a3),d3-d4
	move.l	(a2)+,a3
	movem.w	0(a3),d5-d6
	sub.w	d1,d3				; z of the cross product
	sub.w	d2,d4
	sub.w	d1,d5
	sub.w	d2,d6
	muls.w	d3,d6
	muls.w	d4,d5
	sub.l	d6,d5
	bpl.s	PolyFront
	btst.b	#13,-$e(a2)			; bit 13: show it from behind
	beq.s	.skip
	bset.b	#15,-$e(a2)			; bit 15 = draw it
.skip
	lsr.w	#2,d0				; next polygon
	andi.w	#$7fc,d0
	subi.w	#4,d0
	add.w	d0,a2
	dbf	d7,CheckNext
	rts

PolyFront:
	btst.b	#14,-$e(a2)			; bit 14: show it from the front
	beq.s	.skip
	bset.b	#15,-$e(a2)
.skip
	lsr.w	#2,d0
	andi.w	#$7fc,d0
	subi.w	#4,d0
	add.w	d0,a2
	dbf	d7,CheckNext
	rts

*----------------------------------------------------------------------------
* Smallest and biggest x and y of the visible polygons.
*----------------------------------------------------------------------------
PolySize:
	move.l	PolyPtr,a0
	move.w	(a0)+,d7
	clr.w	GotFirst

SizePoly:
	move.w	(a0)+,d6
	bpl.w	PolyHidden
	lsr.w	#4,d6
	addi.w	#1,d6
	andi.w	#$1ff,d6

SizePoint:
	tst.w	GotFirst
	beq.w	PolyFirst
	move.l	(a0)+,a1
	movem.w	(a1),d4-d5
	cmp.w	d0,d4
	bpl.s	.skip
	move.w	d4,d0
.skip
	cmp.w	d1,d5
	bpl.s	.skip2
	move.w	d5,d1
.skip2
	cmp.w	d4,d2
	bpl.s	.skip3
	move.w	d4,d2
.skip3
	cmp.w	d5,d3
	bpl.s	SizeNextPoint
	move.w	d5,d3

SizeNextPoint:
	dbf	d6,SizePoint

SizeNextPoly:
	dbf	d7,SizePoly
	tst.w	GotFirst			; nothing visible at all?
	beq.w	PolyNothing
	move.l	SizeX1,OldX1			; keep the old size
	move.l	SizeX2,OldX2
	movem.w	d0-d3,SizeX1
	cmpi.w	#80,SizeY2			; clip
	bmi.s	.skip
	move.w	#79,SizeY2
.skip
	cmpi.w	#-79,SizeY2
	bpl.s	.skip2
	move.w	#-79,SizeY2
.skip2
	cmpi.w	#80,SizeY1
	bmi.s	.skip3
	move.w	#79,SizeY1
.skip3
	cmpi.w	#-79,SizeY1
	bpl.s	.skip4
	move.w	#-79,SizeY1
.skip4
	cmpi.w	#$170,SizeX2
	bmi.s	.skip5
	move.w	#$16f,SizeX2
.skip5
	tst.w	SizeX2
	bpl.s	.skip6
	clr.w	SizeX2
.skip6
	cmpi.w	#$170,SizeX1
	bmi.s	.skip7
	move.w	#$16f,SizeX1
.skip7
	tst.w	SizeX1
	bpl.s	.skip8
	clr.w	SizeX1
.skip8
	rts

PolyHidden:
	lsr.w	#2,d6
	andi.w	#$7fc,d6
	addi.w	#8,d6
	add.w	d6,a0
	bra.w	SizeNextPoly

PolyNothing:
	move.w	#1,NoPolys
	rts

PolyFirst:
	move.l	(a0)+,a1
	movem.w	(a1),d0/d2
	movem.w	(a1),d1/d3
	andi.l	#$ffff,d0
	andi.l	#$ffff,d1
	andi.l	#$ffff,d2
	andi.l	#$ffff,d3
	move.w	#1,GotFirst
	bra.w	SizeNextPoint

*----------------------------------------------------------------------------
* Clip all lines and store blitter values for them. The list is used now (draw)
* and 2 frames.. no, next time (erase).
*----------------------------------------------------------------------------
MakeLines:
	move.l	OldList,a5
	move.l	NewList,OldList
	move.l	a5,NewList			; swap lists
	move.l	NewListEnd,OldListEnd
	lea	FillOctants,a3
	lea	Mul46,a4
	move.l	a1,a0
	move.w	(a0)+,PolyCnt

MakePoly:
	move.w	(a0)+,d7
	bpl.s	PolySkip
.loop
	andi.w	#$1fff,d7
	movem.l	(a0),a1-a2			; 2 points
	addq.w	#4,a0
	movem.w	(a1),d0-d1
	movem.w	(a2),d2-d3
	bsr.s	ClipLine			; clip and store
	subi.w	#16,d7
	bpl.s	.loop
	addq.w	#4,a0

NextPoly:
	subq.w	#1,PolyCnt
	bpl.s	MakePoly
	move.l	a5,NewListEnd
	rts

PolySkip:
	andi.w	#$1ff0,d7
	lsr.w	#2,d7
	addi.w	#8,d7
	add.w	d7,a0
	bra.s	NextPoly

ClipLine:
	tst.w	d0				; left
	bpl.s	.skip
	tst.w	d2
	bmi.w	ClipOut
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
	bra.s	.skip2
.skip
	tst.w	d2
	bpl.s	.skip2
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
	cmpi.w	#-79,d1				; top
	bpl.s	.skip3
	cmpi.w	#-79,d3
	bmi.w	ClipOut
	move.w	#-79,d4
	sub.w	d1,d4
	move.w	d2,d5
	sub.w	d0,d5
	muls.w	d5,d4
	move.w	d3,d5
	sub.w	d1,d5
	divs.w	d5,d4
	add.w	d4,d0
	move.w	#-79,d1
	bra.s	.skip4
.skip3
	cmpi.w	#-79,d3
	bpl.s	.skip4
	move.w	#-79,d4
	sub.w	d3,d4
	move.w	d0,d5
	sub.w	d2,d5
	muls.w	d5,d4
	move.w	d1,d5
	sub.w	d3,d5
	divs.w	d5,d4
	add.w	d4,d2
	clr.w	d3
	move.w	#-79,d3
.skip4
	cmpi.w	#79,d1				; bottom
	bmi.s	.skip5
	cmpi.w	#79,d3
	bpl.w	ClipOut
	move.w	d1,d4
	subi.w	#79,d4
	move.w	d2,d5
	sub.w	d0,d5
	muls.w	d5,d4
	move.w	d3,d5
	sub.w	d1,d5
	divs.w	d5,d4
	sub.w	d4,d0
	move.w	#79,d1
	bra.s	.skip6
.skip5
	cmpi.w	#79,d3
	bmi.s	.skip6
	move.w	d3,d4
	subi.w	#79,d4
	move.w	d0,d5
	sub.w	d2,d5
	muls.w	d5,d4
	move.w	d1,d5
	sub.w	d3,d5
	divs.w	d5,d4
	sub.w	d4,d2
	clr.w	d3
	move.w	#79,d3
.skip6
	cmpi.w	#$16f,d0			; right: line in the border, else the fill goes wrong
	bmi.s	.skip7
	cmpi.w	#$16f,d2
	bpl.s	ClipRight
	move.w	d0,d4
	subi.w	#$16f,d4
	move.w	d3,d5
	sub.w	d1,d5
	muls.w	d5,d4
	move.w	d2,d5
	sub.w	d0,d5
	divs.w	d5,d4
	movem.w	d0-d1,-(sp)
	sub.w	d4,d1
	move.w	#$16f,d0
	movem.w	d0-d1,-(sp)
	bsr.w	StoreLine
	movem.w	(sp)+,d0-d3
	move.w	#$16f,d2
	bra.s	ClipStore
.skip7
	cmpi.w	#$16f,d2
	bmi.s	ClipStore
	move.w	d2,d4
	subi.w	#$16f,d4
	move.w	d1,d5
	sub.w	d3,d5
	muls.w	d5,d4
	move.w	d0,d5
	sub.w	d2,d5
	divs.w	d5,d4
	movem.w	d2-d3,-(sp)
	sub.w	d4,d3
	move.w	#$16f,d2
	movem.w	d2-d3,-(sp)
	bsr.w	StoreLine
	movem.w	(sp)+,d0-d3
	move.w	#$16f,d2

ClipStore:
	bsr.w	StoreLine

ClipOut:
	rts

ClipRight:
	move.w	#$16f,d0
	move.w	#$16f,d2
	bra.s	ClipStore

StoreNot:
	rts

StoreLine:
	cmp.w	d1,d3
	beq.s	StoreNot			; horizontal lines are not used for fill
	bmi.s	.skip
	exg	d0,d2
	exg	d1,d3
.skip
	move.w	d0,d5				; one line shorter at the top, move x with it
	sub.w	d2,d5
	asl.w	#5,d5
	ext.l	d5
	move.w	d1,d4
	sub.w	d3,d4
	divs.w	d4,d5
	asl.w	#5,d2
	add.w	d5,d2
	asr.w	#5,d2
	addq.w	#1,d3
	clr.w	d4
	sub.w	d1,d3
	bge.s	.skip2
	neg.w	d3
	bra.s	.skip3
.skip2
	bset.l	#0,d4
.skip3
	sub.w	d0,d2				; octant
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
	clr.w	d5				; shift
	ror.w	#4,d0
	ori.w	#$b00,d0
	move.b	d0,d5
	move.b	#90,d0
	lsl.w	#1,d5
	lsl.w	#1,d1
	move.w	0(a4,d1.w),d1			; y*46
	andi.l	#$ffff,d1
	add.w	d5,d1
	addi.l	#WorkScr,d1
	move.b	0(a3,d4.w),d4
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
	swap	d0
	move.w	d4,d0
	movem.l	d0-d7,-(a5)			; d7 = colour (planes)
	rts
FillOctants:
	dc.b	$0f,$0b,$07,$03,$1f,$17,$1b,$13

EraseLines:
	move.l	OldListEnd,a5
	move.l	OldList,a4
	bra.s	BlitLines

DrawNewLines:
	move.l	NewListEnd,a5
	move.l	NewList,a4

BlitLines:
	btst.b	#14,DMACONR(a6)			; exclusive or: the same routine draws and erases
	bne.s	BlitLines
	move.w	#$2e,BLTCMOD(a6)
	move.w	#$2e,BLTDMOD(a6)
	move.w	#$8000,BLTADAT(a6)
	move.w	#$ffff,BLTAFWM(a6)
	move.w	#$ffff,BLTBDAT(a6)
	bra.w	BlitLineEnd

BlitLine:
	movem.l	(a5)+,d0-d7
.wblit
	btst.b	#14,DMACONR(a6)
	bne.s	.wblit
	move.w	d3,BLTBMOD(a6)
	move.w	d6,BLTAMOD(a6)
	btst.l	#0,d7				; plane 1
	beq.s	.skip
	move.l	d0,BLTCON0(a6)
	move.l	d1,BLTCPT(a6)
	move.l	d5,BLTAPT(a6)
	move.l	d1,BLTDPT(a6)
	move.w	d2,BLTSIZE(a6)
.skip
	addi.l	#$1c92,d1			; plane 2
	btst.l	#1,d7
	beq.s	.skip2
.wblit2
	btst.b	#14,DMACONR(a6)
	bne.s	.wblit2
	move.l	d0,BLTCON0(a6)
	move.l	d5,BLTAPT(a6)
	move.l	d1,BLTCPT(a6)
	move.l	d1,BLTDPT(a6)
	move.w	d2,BLTSIZE(a6)
.skip2
	addi.l	#$1c92,d1			; plane 3
	btst.l	#2,d7
	beq.s	BlitLineEnd
.wblit3
	btst.b	#14,DMACONR(a6)
	bne.s	.wblit3
	move.l	d0,BLTCON0(a6)
	move.l	d5,BLTAPT(a6)
	move.l	d1,BLTCPT(a6)
	move.l	d1,BLTDPT(a6)
	move.w	d2,BLTSIZE(a6)

BlitLineEnd:
	cmp.l	a4,a5
	bne.w	BlitLine
	rts
