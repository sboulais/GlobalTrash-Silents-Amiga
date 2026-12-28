*----------------------------------------------------------------------
* dots.s - transparent sphere of 508 dots
*----------------------------------------------------------------------

*----------------------------------------------------------------------------
* Script command 5. Random points on a sphere: take the vector (0,0,990) and
* rotate it 3 times with random angles.
* A dot can be on two places: behind (plane 1) or in front (plane 2), and the
* planes have different colours. So you can look through it, no mirroring.
*----------------------------------------------------------------------------
Dots:
	lea	DotCols,a0
	move.w	#7,d7				; colours for the distance: 8 * 32 steps
.loop
	move.w	#31,d6
.loop2
DotShade	equ	*+2			; grey tones
	move.l	#$7770222,(a0)+
	dbf	d6,.loop2
	addi.l	#$1110111,DotShade		; brighter
	dbf	d7,.loop
	lea	DotScr,a0			; clear screens
	move.w	#$16ff,d7
.loop3
	clr.l	(a0)+
	dbf	d7,.loop3
	move.w	#255,d7				; multiplication table, -128..127 * -64..63
	lea	DotTab,a0
	move.w	#-128,d0
.loop4
	move.w	#127,d6
	move.w	#-64,d1
.loop5
	move.w	d0,d2
	muls.w	d1,d2
	move.w	d2,(a0)+
	addq.w	#1,d1
	dbf	d6,.loop5
	addq.w	#1,d0
	dbf	d7,.loop4
	bsr.s	DotSphere			; make the sphere
	move.l	#DotCop,COP2LC(a6)
	clr.b	VBFlag
.loop6
	tst.b	VBFlag
	beq.s	.loop6
.loop7
	btst.b	#14,CUSTOM+DMACONR
	bne.s	.loop7
	clr.b	VBFlag				; a busy loop: no waste of time
	bsr.w	DrawDots
	cmpi.w	#$15c,DotY			; until it is out of the screen
	bmi.s	.loop7
	move.l	#EmptyCop,COP2LC(a6)
	rts

DotSphere:
	lea	DotPoints,a4
	move.w	#$1fc,d7			; 509 points
.loop
	clr.w	d0
	move.w	d0,RndSinX
	addi.w	#$800,d0			; + 1/4 = the other one of sine and cosine
	move.w	d0,RndCosX
	bsr.s	Random
	move.w	d0,RndSinY
	addi.w	#$800,d0
	move.w	d0,RndCosY
	bsr.s	Random
	move.w	d0,RndSinZ
	addi.w	#$800,d0
	move.w	d0,RndCosZ
	bsr.s	RotRandom
	dbf	d7,.loop
	rts

Random:
	move.w	RndSeed1,d0
	add.w	d0,RndSeed2
	move.w	RndSeed2,d0
	eor.w	d0,RndSeed3
	move.w	RndSeed3,d0
	sub.w	d0,RndSeed4
	move.w	RndSeed4,d0
	eor.w	d0,RndSeed5
	move.w	RndSeed5,d0
	rts
RndSeed1:
	dc.w	$056d
RndSeed2:
	dc.w	$f47f
RndSeed3:
	dc.w	$9766
RndSeed4:
	dc.w	$30c7
RndSeed5:
	dc.w	$7103

RotRandom:
	andi.w	#$1ffe,RndSinX
	andi.w	#$1ffe,RndCosX
	andi.w	#$1ffe,RndSinY
	andi.w	#$1ffe,RndCosY
	andi.w	#$1ffe,RndSinZ
	andi.w	#$1ffe,RndCosZ
	lea	Cosine,a2
	move.w	#990,d0				; radius 990
	move.w	#0,d1				; around the 1st axis
	move.w	#0,d2
RndSinX	equ	*+2				; patched by the program
	move.w	0(a2),d3
RndCosX	equ	*+2				; patched by the program
	move.w	$800(a2),d4
	move.w	d2,d5
	move.w	d1,d6
	muls.w	d3,d6
	muls.w	d4,d2
	sub.l	d6,d2
	asr.l	#Vec_Reset,d2
	asr.l	#6,d2
	muls.w	d3,d5
	muls.w	d4,d1
	add.l	d5,d1
	asr.l	#Vec_Reset,d1
	asr.l	#6,d1
RndSinY	equ	*+2				; patched by the program
	move.w	0(a2),d3
RndCosY	equ	*+2				; patched by the program
	move.w	$800(a2),d4
	move.w	d0,d6				; around the 2nd axis
	move.w	d2,d5
	muls.w	d3,d2
	muls.w	d4,d0
	sub.l	d2,d0
	asr.l	#Vec_Reset,d0
	asr.l	#6,d0
	muls.w	d3,d6
	muls.w	d4,d5
	add.l	d6,d5
	asr.l	#Vec_Reset,d5
	asr.l	#6,d5
RndSinZ	equ	*+2				; patched by the program
	move.w	0(a2),d3
RndCosZ	equ	*+2				; patched by the program
	move.w	$800(a2),d4
	move.w	d0,d2				; around the 3rd axis
	move.w	d1,d6
	muls.w	d3,d1
	muls.w	d4,d0
	sub.l	d1,d0
	asr.l	#Vec_Reset,d0
	asr.l	#6,d0
	muls.w	d3,d2
	muls.w	d4,d6
	add.l	d2,d6
	asr.l	#Vec_Reset,d6
	asr.l	#6,d6
	asr.w	#3,d0				; the high byte is the row in DotTab
	asr.w	#3,d5
	asr.w	#3,d6
	asl.w	#8,d0
	asl.w	#8,d5
	asl.w	#8,d6
	move.w	d0,(a4)+
	move.w	d5,(a4)+
	move.w	d6,(a4)+
	rts
DotAngX:
	dc.w	$0000
DotAngY:
	dc.w	$0400
DotAngZ:
	dc.w	$0000
DotTime:
	dc.w	$0000
DotY:
	dc.w	$0120
DotMovX:
	dc.w	$0800
DotMovY:
	dc.w	$0800
DotMovZ:
	dc.w	$1000
DotMovAdd:
	dc.l	$00000000
	dc.w	$0010

DrawDots:
	addq.w	#1,DotTime			; timeline: 0-149 come up, -299 rotate,
	cmpi.w	#150,DotTime
	bmi.w	DotComeUp
	addi.w	#32,DotAngX
	addi.w	#-28,DotAngY
	addi.w	#34,DotAngZ
	cmpi.w	#300,DotTime			; ..-701 fly around, then fall down
	bmi.w	DotNoMove
	cmpi.w	#$2be,DotTime
	bmi.s	DotFly
	addi.w	#-50,DotMovX			; falling
	addi.w	#20,DotMovY
	addi.w	#-52,DotMovZ
	addq.w	#2,DotY
	bra.w	DotMove

DotFly:
	addi.w	#-32,DotMovX
	addi.w	#20,DotMovY
	addi.w	#-32,DotMovZ

DotMove:
	lea	Cosine,a0			; the whole sphere is moved by the copper
	movem.w	DotMovX,d0-d2
	andi.w	#$1ffe,d0
	andi.w	#$1ffe,d1
	andi.w	#$1ffe,d2
	move.w	0(a0,d2.w),d2
	asr.w	#1,d2
	addi.w	#$3000,d2
	move.l	#$1fc000,d7			; zoom factor
	divs.w	d2,d7
	move.w	0(a0,d1.w),d1			; y
	ext.l	d1
	asl.l	#5,d1
	add.l	DotMovAdd,d1
	divs.w	d2,d1
	add.w	DotY,d1
	move.w	0(a0,d0.w),d0			; x
	ext.l	d0
	asl.l	#6,d0
	divs.w	d2,d0
	addq.w	#8,d0
	move.b	d0,d3				; scroll in both nibbles
	andi.b	#$f,d3
	move.b	d3,d4
	lsl.b	#4,d4
	add.b	d3,d4
	move.b	d4,DotScroll
	asr.w	#4,d0				; rest of x with ddfstrt, 16 pixels = 8
	asl.w	#3,d0
	addi.w	#104,d0
	move.w	d0,DotDdfStrt
	addi.w	#56,d0
	move.w	d0,DotDdfStop
	bra.s	DotSetup

DotComeUp:
	addi.w	#32,DotAngX
	cmpi.w	#145,DotY
	bmi.s	DotNoMove
	subq.w	#2,DotY

DotNoMove:
	move.w	DotY,d1
	move.l	#$1fc,d7			; no zoom

DotSetup:
	cmpi.w	#$120,d1
	bmi.s	.skip
	move.w	#$120,d1
.skip
	lsl.w	#5,d1				; y by changing the bitplane address
	move.w	#$1000,d6
	sub.w	d1,d6
	move.w	DotScrLo2,d0			; swap screens
	move.w	DotScrLo,DotScrLo2
	move.w	d0,DotScrLo
	move.w	d0,DotClrPt			; the copper clears the other one with the blitter!
	add.w	d6,d0
	move.w	d0,DotPt1
	addi.w	#16,d0
	move.w	d0,DotPt2
	lea	DotCols,a1
	move.w	d7,d1				; colours from the zoom factor
	lsl.w	#1,d1
	andi.b	#$fc,d1
	move.w	0(a1,d1.w),d0
	move.w	d0,DotCol1
	move.w	d0,DotCol3
	move.w	2(a1,d1.w),d0
	move.w	d0,DotCol2
	lea	Cosine,a2
	movem.w	DotAngX,d0-d2			; sines straight into the code
	andi.w	#$1ffe,d0
	move.w	0(a2,d0.w),d3
	move.w	d3,MatB1
	move.w	d3,MatC1
	addi.w	#$800,d0
	andi.w	#$1ffe,d0
	move.w	0(a2,d0.w),d0
	move.w	d0,MatB2
	move.w	d0,MatC2
	andi.w	#$1ffe,d1
	move.w	0(a2,d1.w),d0
	move.w	d0,MatA1
	move.w	d0,MatB3
	move.w	d0,MatC3
	addi.w	#$800,d1
	andi.w	#$1ffe,d1
	move.w	0(a2,d1.w),d0
	move.w	d0,MatA2
	move.w	d0,MatB4
	move.w	d0,MatC4
	andi.w	#$1ffe,d2
	move.w	0(a2,d2.w),d0
	move.w	d0,MatA3
	move.w	d0,MatB5
	move.w	d0,MatC5
	addi.w	#$800,d2
	andi.w	#$1ffe,d2
	move.w	0(a2,d2.w),d0
	move.w	d0,MatA4
	move.w	d0,MatB6
	move.w	d0,MatC6
; the nine products of the rotation matrix. Only the low byte (even) of
; each goes into the loop below: it is the column in DotTab
	move.l	d7,d0				; x axis
	moveq	#0,d1
	moveq	#0,d2
	move.w	d0,d5
MatA1	equ	*+2				; patched by the program
	muls.w	#0,d5
MatA2	equ	*+2				; patched by the program
	muls.w	#0,d0
	asl.l	#2,d0
	swap	d0
	swap	d5
	move.w	d0,d6
MatA3	equ	*+2				; patched by the program
	muls.w	#0,d6
MatA4	equ	*+2				; patched by the program
	muls.w	#0,d0
	swap	d0
	swap	d6
	andi.b	#$fe,d0
	andi.b	#$fe,d5
	andi.b	#$fe,d6
	move.b	d0,DotXx
	move.b	d5,DotXy
	move.b	d6,DotXz
	moveq	#0,d0				; y axis
	move.l	d7,d1
	moveq	#0,d2
	move.w	d1,d6
MatB1	equ	*+2				; patched by the program
	muls.w	#0,d6
MatB2	equ	*+2				; patched by the program
	muls.w	#0,d1
	sub.l	d6,d2
	asl.l	#2,d2
	swap	d2
	asl.l	#2,d1
	swap	d1
	move.w	d2,d5
MatB3	equ	*+2				; patched by the program
	muls.w	#0,d2
MatB4	equ	*+2				; patched by the program
	muls.w	#0,d5
	sub.l	d2,d0
	asl.l	#2,d0
	swap	d0
	swap	d5
MatB5	equ	*+2				; patched by the program
	move.w	#0,d3
MatB6	equ	*+2				; patched by the program
	move.w	#0,d4
	move.w	d0,d2
	move.w	d1,d6
	muls.w	d3,d1
	muls.w	d4,d0
	sub.l	d1,d0
	swap	d0
	muls.w	d3,d2
	muls.w	d4,d6
	add.l	d2,d6
	swap	d6
	andi.b	#$fe,d0
	andi.b	#$fe,d5
	andi.b	#$fe,d6
	move.b	d0,DotYx
	move.b	d5,DotYy
	move.b	d6,DotYz
	moveq	#0,d0				; z axis
	move.l	d7,d1
	move.l	d7,d2
MatC1	equ	*+2				; patched by the program
	muls.w	#0,d1
MatC2	equ	*+2				; patched by the program
	muls.w	#0,d2
	asl.l	#2,d2
	swap	d2
	asl.l	#2,d1
	swap	d1
	move.w	d2,d5
MatC3	equ	*+2				; patched by the program
	muls.w	#0,d2
MatC4	equ	*+2				; patched by the program
	muls.w	#0,d5
	sub.l	d2,d0
	asl.l	#2,d0
	swap	d0
	swap	d5
MatC5	equ	*+2				; patched by the program
	move.w	#0,d3
MatC6	equ	*+2				; patched by the program
	move.w	#0,d4
	move.w	d0,d2
	move.w	d1,d6
	muls.w	d3,d1
	muls.w	d4,d0
	sub.l	d1,d0
	swap	d0
	muls.w	d3,d2
	muls.w	d4,d6
	add.l	d2,d6
	swap	d6
	andi.b	#$fe,d0
	andi.b	#$fe,d5
	andi.b	#$fe,d6
	move.b	d0,DotZx
	move.b	d5,DotZy
	move.b	d6,DotZz

*----------------------------------------------------------------------------
* 509 dots. No mul at all: 9 lookups in a table. 1 screen is 32 bytes wide
* because of the interleave (2*16), so y*32 is only a mask.
*----------------------------------------------------------------------------
Dot508:
	move.b	#7,d4
	lea	DotPoints,a0
	lea	DotTabMid,a1
	move.l	DotScrPt,a4			; plane 1 and 2
	move.l	a4,a5
	add.w	#$808,a4
	add.w	#$818,a5
	move.w	#$1fc,d7			; 509

DotLoop:
	movem.w	(a0)+,d1-d3
DotXx	equ	*+3				; patched by the program
	move.w	0(a1,d1.w),d0			; low byte is written by the code above
DotYy	equ	*+3				; patched by the program
	move.w	0(a1,d2.w),d5
DotZz	equ	*+3				; patched by the program
	move.w	0(a1,d3.w),d6
DotXy	equ	*+3				; patched by the program
	add.w	0(a1,d1.w),d5
DotYz	equ	*+3				; patched by the program
	add.w	0(a1,d2.w),d6
DotZx	equ	*+3				; patched by the program
	add.w	0(a1,d3.w),d0
DotXz	equ	*+3				; patched by the program
	add.w	0(a1,d1.w),d6
DotYx	equ	*+3				; patched by the program
	add.w	0(a1,d2.w),d0
DotZy	equ	*+3				; patched by the program
	add.w	0(a1,d3.w),d5
	bpl.s	DotFront			; z: behind or in front?
	asr.w	#7,d0
	asr.w	#2,d6
	andi.b	#$e0,d6
	move.b	d0,d5
	asr.b	#3,d0
	eor.b	d4,d5
	add.w	d6,d0
	bset.b	d5,0(a4,d0.w)			; bset = and not or, no colour mix
	dbf	d7,DotLoop
	rts

DotFront:
	asr.w	#7,d0
	asr.w	#2,d6
	andi.b	#$e0,d6
	move.b	d0,d5
	asr.b	#3,d0
	eor.b	d4,d5
	add.w	d6,d0
	bset.b	d5,0(a5,d0.w)
	dbf	d7,DotLoop
	rts
	dc.w	$0007
DotScrLo:
	dc.w	$b800
DotScrPt:
	dc.w	$0007
DotScrLo2:
	dc.w	$dc00
DotCop:
	dc.w	$7407,$fffe			; wait line 116
	dc.w	COLOR00,$0000
	dc.w	BPLCON0,$0200			; 0 bitplanes
	dc.w	DIWSTRT,$7551
	dc.w	DIWSTOP,$2cf1
	dc.w	DDFSTRT
DotDdfStrt:
	dc.w	$0068
	dc.w	DDFSTOP
DotDdfStop:
	dc.w	$00a0
	dc.w	$0102
	dc.b	$00
DotScroll:
	dc.b	$00
	dc.w	$0104
	dc.w	BLTDDAT,$0180
	dc.w	BLTDDAT,$0182
DotCol1:
	dc.w	$0fff
	dc.w	$0184
DotCol2:
	dc.w	$0888
	dc.w	$0186
DotCol3:
	dc.w	$0fff
	dc.w	$00e0
	dc.w	$0007,$00e2
DotPt1:
	dc.w	$b800
	dc.w	$00e4
	dc.w	$0007,$00e6
DotPt2:
	dc.w	$b810
	dc.w	$0108
	dc.w	ADKCONR,$010a
	dc.w	ADKCONR,$7507
	dc.w	$fffe,$0100
	dc.w	$2200,$ffe1
	dc.w	$fffe,$1301
	dc.w	$fffe,$0100
	dc.w	$0200

*----------------------------------------------------------------------------
* The copper starts the blitter below the screen. (copcon was set at start)
*----------------------------------------------------------------------------
	dc.w	$0040
	dc.w	BPLCON0,$0042			; 0 bitplanes
	dc.w	BLTDDAT,$0066
	dc.w	BLTDDAT,$0054
	dc.w	$0007,$0056
DotClrPt:
	dc.w	$e000
	dc.w	$0058
	dc.w	$4008,$0088
	dc.w	BLTDDAT
