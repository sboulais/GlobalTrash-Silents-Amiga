*----------------------------------------------------------------------
* logo.s - rotating logos
*----------------------------------------------------------------------

*----------------------------------------------------------------------------
* Script command $b. The logo is rotated as line vector, with 2 big tables
* instead of muls and divs. Then the picture of it is faded in.
*----------------------------------------------------------------------------
Logos:
	movem.l	d0-d7/a0-a6,-(sp)
	lea	Spr0Dat,a0			; clear 2 sprites
	lea	Spr1Dat,a1
	move.w	#15,d7
.loop
	clr.l	(a0)+
	clr.l	(a1)+
	dbf	d7,.loop
	lea	LogScrBuf,a0			; clear the screens
.loop2
	clr.w	(a0)+
	cmp.l	#EndMem,a0
	bne.s	.loop2
	move.w	#$1ff,d7			; multiplication table 512 * 64
	lea	RotTab,a0
	move.w	#$ff00,d0
.loop3
	move.w	#63,d6
	move.w	#-32,d1
.loop4
	move.w	d0,d2
	muls.w	d1,d2
	move.w	d2,(a0)+
	addq.w	#1,d1
	dbf	d6,.loop4
	addq.w	#1,d0
	dbf	d7,.loop3
	lea	DivTab,a0			; 1/z table
	move.w	#$3fff,d7
	move.w	#$201,d0
.loop5
	move.l	#$400000,d1
	divs.w	d0,d1
	move.w	d1,(a0)+
	addq.w	#1,d0
	dbf	d7,.loop5
	lea	LogoY40,a0			; y*40
	move.w	#159,d7
	clr.w	d0
.loop6
	move.w	d0,(a0)+
	addi.w	#40,d0
	dbf	d7,.loop6
	move.l	FirstVec+84,LogoOldIrq		; own interrupt, for the blitter
	move.l	#LogoIrq,FirstVec+84
	move.l	#LogoCop,COP2LC(a6)		; show the lines
	move.l	LogoPtr,a0			; next logo in the list
	move.l	(a0)+,LogoPts			; points
	bne.s	.skip				; end of the list
	lea	LogoList,a0
	move.l	(a0)+,LogoPts
.skip
	move.l	(a0)+,LogoLnes			; lines
	move.l	(a0)+,LogoAngX			; angles
	move.w	(a0)+,LogoAngZ
	move.w	(a0)+,LogoSpdX			; speeds
	move.w	(a0)+,LogoSpdY
	move.w	(a0)+,LogoSpdZ
	move.w	(a0)+,LogoPosZ			; position
	move.w	(a0)+,LogoPosY
	move.w	(a0)+,LogoPosX
	move.w	(a0),LogoCenX			; rotation centre
	move.w	(a0),LogoCenY
	move.w	(a0)+,LogoCenZ
	move.l	(a0)+,LogoPalPtr		; palette
	move.b	(a0)+,LogoTop			; first and last line of the picture
	move.b	(a0)+,LogoBottom
	clr.b	LogoFlag
	move.l	(a0)+,d0			; picture address
	move.w	d0,LogoPt1Lo
	swap	d0
	move.w	d0,LogoPt1Hi
	swap	d0
	addi.l	#22,d0
	move.w	d0,LogoPt2Lo
	swap	d0
	move.w	d0,LogoPt2Hi
	swap	d0
	addi.l	#22,d0
	move.w	d0,LogoPt3Lo
	swap	d0
	move.w	d0,LogoPt3Hi
	move.w	(a0)+,LogoCon1			; modulo..: bplcon1 = position
	move.l	a0,LogoPtr
	move.w	#$fff,LogoCols			; picture in white
	move.w	#$fff,LogoCol2
	move.w	#$fff,LogoCol3
	move.w	#$fff,LogoCol4
	move.w	#$fff,LogoCol5
	move.w	#$fff,LogoCol6
	move.w	#$fff,LogoCol7
	move.w	#$335,LogoLineCol1		; the lines
	move.w	#$ddf,LogoLineCol2
	move.w	#$779,LogoLineCol3

LogoLoop:
	tst.b	VBFlag
	beq.s	LogoLoop
	bsr.w	LogoCopy			; blitter: make the last one darker = copy to plane 2..
	bsr.w	LogoRotate
.loop
	tst.b	LogoCleared			; ..and when it is ready the interrupt clears the screen
	beq.s	.loop
	clr.b	LogoCleared
	bsr.w	LogoSwap
	bsr.w	LogoLines			; draw
	clr.b	VBFlag
	cmpi.w	#$1800,LogoAngX			; until the logo is straight in front of us
	bne.s	LogoLoop

LogoStop:
	tst.b	VBFlag
	beq.s	LogoStop
	bsr.w	LogoCopy
.loop
	tst.b	LogoCleared
	beq.s	.loop
	clr.b	LogoCleared
.loop2
	cmpi.b	#$fc,VHPOSR(a6)			; line $fc
	bne.s	.loop2
	bsr.w	LogoSwap
	move.w	#16,d7
	clr.b	VBFlag
.loop3
	tst.b	VBFlag
	beq.s	.loop3
	clr.b	VBFlag
	dbf	d7,.loop3
	move.w	#16,d7				; flash to white
	clr.b	VBFlag
.loop4
	tst.b	VBFlag
	beq.s	.loop4
	move.w	#$fff,d1
	move.w	LogoLineCol1,d0
	bsr.w	FadeColour
	move.w	d0,LogoLineCol1
	move.w	LogoLineCol2,d0
	bsr.w	FadeColour
	move.w	d0,LogoLineCol2
	move.w	LogoLineCol3,d0
	bsr.w	FadeColour
	move.w	d0,LogoLineCol3
	clr.b	VBFlag
	dbf	d7,.loop4
	move.l	#LogoCop2,COP2LC(a6)		; the picture
	move.w	#16,d7
	clr.b	VBFlag
.loop5
	tst.b	VBFlag
	beq.s	.loop5
	lea	LogoCols,a0			; and fade to the real colours
LogoPalPtr	equ	*+2			; patched by the program
	move.l	#0,a1
	move.w	#6,d6
.loop6
	move.w	(a1)+,d1
	move.w	(a0),d0
	bsr.w	FadeColour
	move.w	d0,(a0)
	addq.w	#4,a0
	dbf	d6,.loop6
	clr.b	VBFlag
	dbf	d7,.loop5
	move.w	#100,d7				; 2 seconds
.loop7
	tst.b	VBFlag
	beq.s	.loop7
	clr.b	VBFlag
	dbf	d7,.loop7
	move.w	#16,d7				; fade out
.loop8
	tst.b	VBFlag
	beq.s	.loop8
	move.w	#6,d6
	clr.w	d1
	lea	LogoCols,a0
.loop9
	move.w	(a0),d0
	bsr.w	FadeColour
	move.w	d0,(a0)
	addq.w	#4,a0
	dbf	d6,.loop9
	clr.b	VBFlag
	dbf	d7,.loop8
	move.l	LogoOldIrq,FirstVec+84		; give the interrupt back
	move.l	#EmptyCop,COP2LC(a6)
	movem.l	(sp)+,d0-d7/a0-a6
	rts
LogoPtr:
	dc.l	LogoList
LogoPal1:
	dc.w	$0fff,$0dde,$0bbc,$099b,$077a,$0558,$0447

*----------------------------------------------------------------------------
* points.l, lines.l, angle x y z, speed x y z, position x y z, centre,
* palette.l, first line.b, last line.b, picture.l, bplcon1
*----------------------------------------------------------------------------
LogoList:
	dc.l	Logo1Pts
	dc.l	Logo1Lines
	dc.w	$0914,$0618,$06a2,$0014,$0018,$0022,$cd1f,$2450,$22af,$ffc2
	dc.l	LogoPal1
	dc.b	$91,$ed
	dc.l	Logo1Gfx
	dc.w	$0088
	dc.l	Logo2Pts
	dc.l	Logo2Lines
	dc.w	$0cfc,$0e08,$14fc,$000c,$ffe8,$000c,$da8b,$2755,$e6da,$003e
	dc.l	Logo2Pal
	dc.b	$97,$e6
	dc.l	Logo2Gfx
	dc.w	$0022
	dc.l	Logo3Pts
	dc.l	Logo3Lines
	dc.w	$1954,$0414,$13ec,$fffe,$001e,$ffe2,$db85,$fa18,$2d44,$ffc2
	dc.l	Logo3Pal
	dc.b	$95,$ed
	dc.l	Logo3Gfx
	dc.w	$0099
	dc.l	0				; end
LogoCleared:
	dc.w	$0000

*----------------------------------------------------------------------------
* Level 3 interrupt with blitter: when the copy to plane 2 is done, start
* the clear at once. The processor does not have to wait.
*----------------------------------------------------------------------------
LogoIrq:
	btst.b	#5,$1f(a6)			; vertical blank or blitter?
	bne.s	.skip
	bsr.s	LogoClear
	move.w	#$40,INTREQ(a6)			; only once
	move.w	#$40,INTENA(a6)			; interrupts BLIT
	rte
.skip
LogoOldIrq	equ	*+2			; patched by the program
	jmp	$0
LogoAngX:
	dc.w	$1800
LogoAngY:
	dc.w	$1800
LogoAngZ:
	dc.w	$0000

LogoSwap:
	move.w	LogoScrLo,d0
	move.w	LogoScrLo2,LogoScrLo
	move.w	d0,LogoScrLo2
	addi.w	#40,d0
	move.w	d0,LogoPl1
	addi.w	#40,d0
	move.w	d0,LogoPl2
	rts

LogoClear:
	btst.b	#14,DMACONR(a6)
	bne.s	LogoClear
	move.l	#$1000000,BLTCON0(a6)		; channels D, D=0 (clear)
	move.l	#LogScrBuf,BLTDPT(a6)
	clr.w	BLTDMOD(a6)
	move.w	#$2814,BLTSIZE(a6)		; 160 lines x 20 words
	move.b	#1,LogoCleared
	rts

LogoCopy:
	btst.b	#14,DMACONR(a6)			; the old picture goes to plane 2 = shadow
	bne.s	LogoCopy
	move.l	#$9f00012,BLTCON0(a6)		; channels AD, D=A
	move.l	#$ffffffff,BLTAFWM(a6)
	move.l	#LogScrBuf2,BLTAPT(a6)
	move.l	LogoScr,d0
	addi.w	#$18fe,d0
	move.l	d0,BLTDPT(a6)
	clr.l	BLTAMOD(a6)
	move.w	#$2814,BLTSIZE(a6)		; 160 lines x 20 words
	move.w	#$40,INTREQ(a6)			; clear requests BLIT
	move.w	#$8040,INTENA(a6)		; interrupt when it is ready
	rts
LogoScrHi:
	dc.w	$0007
LogoScrLo2:
	dc.w	$cdb0
LogoScr:
	dc.w	$0007
LogoScrLo:
	dc.w	$e6d8
LogoFlag:
	dc.w	$0000

*----------------------------------------------------------------------------
* Rotate all points. x*cos etc. comes from RotTab: row = coefficient, column =
* coordinate -32..31.
*----------------------------------------------------------------------------
LogoRotate:
LogoSpdX	equ	*+2			; patched by the program
	addi.w	#0,LogoAngX
LogoSpdY	equ	*+2			; patched by the program
	addi.w	#0,LogoAngY
LogoSpdZ	equ	*+2			; patched by the program
	addi.w	#0,LogoAngZ
	andi.l	#$1ffe1ffe,LogoAngX
	andi.w	#$1ffe,LogoAngZ
	lea	Cosine,a2
	movem.w	LogoAngX,d0-d2
	move.w	0(a2,d0.w),d3			; sines into the code
	move.w	d3,RotSinX
	addi.w	#$800,d0
	andi.w	#$1ffe,d0
	move.w	0(a2,d0.w),d0
	move.w	d0,RotCosX
	move.w	0(a2,d1.w),d0
	move.w	d0,RotSinY1
	move.w	d0,RotSinY2
	addi.w	#$800,d1
	andi.w	#$1ffe,d1
	move.w	0(a2,d1.w),d0
	move.w	d0,RotCosY1
	move.w	d0,RotCosY2
	move.w	0(a2,d2.w),d0
	move.w	d0,RotSinZ1
	move.w	d0,RotSinZ2
	addi.w	#$800,d2
	andi.w	#$1ffe,d2
	move.w	0(a2,d2.w),d0
	move.w	d0,RotCosZ1
	move.w	d0,RotCosZ2
	move.l	#254,d0				; rotate (254,0,0) = first column of the matrix
	clr.l	d1
	clr.l	d2
RotSinY1	equ	*+2			; patched by the program
	move.w	#0,d3
RotCosY1	equ	*+2			; patched by the program
	move.w	#0,d4
	move.w	d0,d5
	muls.w	d4,d0
	asr.l	#Vec_Reset,d0
	asr.l	#6,d0
	muls.w	d3,d5
	asr.l	#7,d5
RotSinZ1	equ	*+2			; patched by the program
	move.w	#0,d3
RotCosZ1	equ	*+2			; patched by the program
	move.w	#0,d4
	move.w	d0,d6
	muls.w	d4,d0
	asr.l	#7,d0
	muls.w	d3,d6
	asr.l	#7,d6
	andi.b	#$80,d5				; *128 = row in the table
	andi.b	#$80,d0
	andi.b	#$80,d6
	move.w	d0,RotXx
	move.w	d5,RotXy
	move.w	d6,RotXz
	clr.l	d0				; rotate (0,254,0) = second column
	move.l	#254,d1
	clr.l	d2
RotSinX	equ	*+2				; patched by the program
	move.w	#0,d3
RotCosX	equ	*+2				; patched by the program
	move.w	#0,d4
	move.w	d1,d6
	muls.w	d3,d6
	sub.l	d6,d2
	asr.l	#Vec_Reset,d2
	asr.l	#6,d2
	muls.w	d4,d1
	asr.l	#Vec_Reset,d1
	asr.l	#6,d1
RotSinY2	equ	*+2			; patched by the program
	move.w	#0,d3
RotCosY2	equ	*+2			; patched by the program
	move.w	#0,d4
	move.w	d2,d5
	muls.w	d3,d2
	sub.l	d2,d0
	asr.l	#Vec_Reset,d0
	asr.l	#6,d0
	muls.w	d4,d5
	asr.l	#7,d5
RotSinZ2	equ	*+2			; patched by the program
	move.w	#0,d3
RotCosZ2	equ	*+2			; patched by the program
	move.w	#0,d4
	move.w	d0,d2
	move.w	d1,d6
	muls.w	d3,d1
	muls.w	d4,d0
	sub.l	d1,d0
	asr.l	#7,d0
	muls.w	d3,d2
	muls.w	d4,d6
	add.l	d2,d6
	asr.l	#7,d6
	andi.b	#$80,d5
	andi.b	#$80,d0
	andi.b	#$80,d6
	move.w	d0,RotZz
	move.w	d5,RotYx
	move.w	d6,RotZx
	lea	RotTabMid,a1			; flat logo: z is always 0, so 6 lookups are enough
LogoCenX	equ	*+2			; patched by the program
	move.w	#62,d0				; where is the centre now?
	clr.w	d5
	add.w	RotXx,d0
	move.w	0(a1,d0.w),d0
	add.w	RotYx,d5
	move.w	0(a1,d5.w),d5
LogoCenY	equ	*+2			; patched by the program
	move.w	#62,d1
	clr.w	d6
	add.w	RotXy,d1
	add.w	0(a1,d1.w),d5
	add.w	RotZx,d6
	move.w	0(a1,d6.w),d6
LogoCenZ	equ	*+2			; patched by the program
	move.w	#62,d1
	clr.w	d2
	add.w	RotXz,d1
	add.w	0(a1,d1.w),d6
	add.w	RotZz,d2
	add.w	0(a1,d2.w),d0
	asr.w	#6,d5				; move so it comes home
	add.w	d5,LogoPosZ
	asr.w	#6,d0
	add.w	d0,LogoPosY
	asr.w	#6,d6
	add.w	d6,LogoPosX

LogoPoints:
	move.b	#7,d4
	move.l	LogoPts,a0
	lea	RotTabMid,a1
	lea	DivTab,a2
	lea	LogoXY,a3
	add.w	#$2af8,a2			; middle of the table
	move.w	(a0)+,d7
.loop
	movem.w	(a0),d0/d5
RotXx	equ	*+2				; patched by the program
	addi.w	#0,d0
	move.w	0(a1,d0.w),d0
RotYx	equ	*+2				; patched by the program
	addi.w	#0,d5
	move.w	0(a1,d5.w),d5
	movem.w	(a0),d1/d6
RotXy	equ	*+2				; patched by the program
	addi.w	#0,d1
	add.w	0(a1,d1.w),d5
RotZx	equ	*+2				; patched by the program
	addi.w	#0,d6
	move.w	0(a1,d6.w),d6
	movem.w	(a0)+,d1-d2
RotXz	equ	*+2				; patched by the program
	addi.w	#0,d1
	add.w	0(a1,d1.w),d6
RotZz	equ	*+2				; patched by the program
	addi.w	#0,d2
	add.w	0(a1,d2.w),d0
LogoPosZ	equ	*+2			; patched by the program
	addi.w	#0,d5
	asr.w	#2,d5				; z -> 1/z
	asl.w	#1,d5
LogoPosY	equ	*+2			; patched by the program
	addi.w	#0,d0
LogoPosX	equ	*+2			; patched by the program
	addi.w	#0,d6
	muls.w	0(a2,d5.w),d0
	muls.w	0(a2,d5.w),d6
	asr.l	#Vec_Reset,d0
	asr.l	#Vec_Reset,d6
	asr.l	#Vec_Reset,d0
	asr.l	#Vec_Reset,d6
	addi.w	#160,d6				; centre of the screen
	move.w	d6,(a3)+
	move.w	d0,(a3)+
	dbf	d7,.loop
	rts

LogoLines:
	btst.b	#14,DMACONR(a6)
	bne.s	LogoLines
	move.w	#$28,BLTCMOD(a6)
	move.w	#$28,BLTDMOD(a6)
	move.w	#$8000,BLTADAT(a6)
	move.w	#$ffff,BLTAFWM(a6)
	move.w	#$ffff,BLTBDAT(a6)
	move.l	LogoLnes,a0
	lea	LogoOctants,a3
	lea	LogoY40Mid,a4

*----------------------------------------------------------------------------
* Clipped lines. The 4 borders are done one after the other.
*----------------------------------------------------------------------------
LogoNextLine:
	movem.l	(a0)+,a1-a2
	cmp.l	#0,a1
	beq.w	LogoLineEnd
	movem.w	(a1),d0-d1			; 2 points
	movem.w	(a2),d2-d3
	tst.w	d0				; left
	bpl.s	.skip
	tst.w	d2
	bmi.w	LogoNoDraw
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
	cmpi.w	#-80,d1				; top
	bpl.s	.skip3
	cmpi.w	#-80,d3
	bmi.w	LogoNoDraw
	move.w	#-80,d4
	sub.w	d1,d4
	move.w	d2,d5
	sub.w	d0,d5
	muls.w	d5,d4
	move.w	d3,d5
	sub.w	d1,d5
	divs.w	d5,d4
	add.w	d4,d0
	move.w	#-80,d1
	bra.s	.skip4
.skip3
	cmpi.w	#-80,d3
	bpl.s	.skip4
	move.w	#-80,d4
	sub.w	d3,d4
	move.w	d0,d5
	sub.w	d2,d5
	muls.w	d5,d4
	move.w	d1,d5
	sub.w	d3,d5
	divs.w	d5,d4
	add.w	d4,d2
	clr.w	d3
	move.w	#-80,d3
.skip4
	cmpi.w	#79,d1				; bottom
	bmi.s	.skip5
	cmpi.w	#79,d3
	bpl.w	LogoNoDraw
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
	cmpi.w	#$13f,d0			; right. The part outside becomes a line in the border: only
	bmi.s	.skip7
	cmpi.w	#$13f,d2
	bpl.s	LogoOutside
	move.w	d0,d4				; needed for filled vectors, but it is the same routine
	subi.w	#$13f,d4
	move.w	d3,d5
	sub.w	d1,d5
	muls.w	d5,d4
	move.w	d2,d5
	sub.w	d0,d5
	divs.w	d5,d4
	movem.w	d0-d1,-(sp)
	sub.w	d4,d1
	move.w	#$13f,d0
	movem.w	d0-d1,-(sp)
	bsr.s	LogoLine
	movem.w	(sp)+,d0-d3
	move.w	#$13f,d2
	bra.s	LogoDoLine
.skip7
	cmpi.w	#$13f,d2
	bmi.s	LogoDoLine
	move.w	d2,d4
	subi.w	#$13f,d4
	move.w	d1,d5
	sub.w	d3,d5
	muls.w	d5,d4
	move.w	d0,d5
	sub.w	d2,d5
	divs.w	d5,d4
	movem.w	d2-d3,-(sp)
	sub.w	d4,d3
	move.w	#$13f,d2
	movem.w	d2-d3,-(sp)
	bsr.s	LogoLine
	movem.w	(sp)+,d0-d3
	move.w	#$13f,d2

LogoDoLine:
	bsr.s	LogoLine

LogoNoDraw:
	bra.w	LogoNextLine

LogoOutside:
	move.w	#$13f,d0
	move.w	#$13f,d2
	bra.s	LogoDoLine

LogoLineEnd:
	rts

LogoNoLine:
	rts

*----------------------------------------------------------------------------
* Blitter line for filled vectors: exclusive or and 1 dot per line. d0-d3 =
* x1,y1,x2,y2
*----------------------------------------------------------------------------
LogoLine:
	cmp.w	d1,d3
	beq.s	LogoNoLine
	bmi.s	.skip				; always draw upwards
	exg	d0,d2
	exg	d1,d3
.skip
	addq.w	#1,d3
	clr.w	d4
	sub.w	d1,d3
	bge.s	.skip2				; find the octant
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
	clr.w	d5
	ror.w	#4,d0				; x and 15 is the shift
	ori.w	#$b00,d0
	move.b	d0,d5
	move.b	#90,d0				; a exclusive or c
	lsl.w	#1,d5
	lsl.w	#1,d1
	move.w	0(a4,d1.w),d1			; y*40, no mulu
	andi.l	#$ffff,d1
	add.w	d5,d1
	addi.l	#LogScrBuf,d1
	move.b	0(a3,d4.w),d4			; bltcon1 for this octant
	add.l	d3,d3
.wblit
	btst.b	#14,DMACONR(a6)			; don't touch the registers before it is ready
	bne.s	.wblit
	move.w	d3,BLTBMOD(a6)
	sub.w	d2,d3
	bge.s	.skip8
	ori.b	#$40,d4				; sign bit
.skip8
	move.l	d3,BLTAPT(a6)			; 2*dy-dx
	sub.w	d2,d3
	move.w	d3,BLTAMOD(a6)			; 2*dy-2*dx
	move.w	d4,BLTCON1(a6)
	move.w	d0,BLTCON0(a6)
	move.l	d1,BLTCPT(a6)
	move.l	d1,BLTDPT(a6)
	asl.w	#6,d2				; length+1, 2 words wide
	addi.w	#66,d2
	move.w	d2,BLTSIZE(a6)
	rts
LogoOctants:
	dc.b	$0f,$0b,$07,$03,$1f,$17,$1b,$13
LogoY40:					; from line -80
	ds.w	80
LogoY40Mid:
	ds.w	80
LogoCop2:					; the picture
	dc.w	$7407,$fffe			; wait line 116
	dc.w	COLOR00,$0000
	dc.w	BPLCON0,$0200			; 0 bitplanes
	dc.w	BPLCON1
LogoCon1:
	dc.w	$0000
	dc.w	BPLCON2,$0000
	dc.w	BPL1MOD,$002c
	dc.w	BPL2MOD,$002c
	dc.w	DDFSTRT,$0058
	dc.w	DDFSTOP,$00a8
	dc.w	BPL1PTH
LogoPt1Hi:
	dc.w	$0003
	dc.w	BPL1PTL
LogoPt1Lo:
	dc.w	$a1a8
	dc.w	BPL2PTH
LogoPt2Hi:
	dc.w	$0003
	dc.w	BPL2PTL
LogoPt2Lo:
	dc.w	$a1be
	dc.w	BPL3PTH
LogoPt3Hi:
	dc.w	$0003
	dc.w	BPL3PTL
LogoPt3Lo:
	dc.w	$a1d4
	dc.w	COLOR01
LogoCols:
	dc.w	$0000
	dc.w	COLOR02
LogoCol2:
	dc.w	$0000
	dc.w	COLOR03
LogoCol3:
	dc.w	$0000
	dc.w	COLOR04
LogoCol4:
	dc.w	$0000
	dc.w	COLOR05
LogoCol5:
	dc.w	$0000
	dc.w	COLOR06
LogoCol6:
	dc.w	$0000
	dc.w	COLOR07
LogoCol7:
	dc.w	$0000
LogoTop:
	dc.w	$9101,$fffe			; wait line 145
	dc.w	BPLCON0,$3200			; 3 bitplanes
LogoBottom:
	dc.w	$ed01,$fffe			; wait line 237
	dc.w	BPLCON0,$0200			; 0 bitplanes
	dc.w	$ffe1,$fffe			; wait line 255
	dc.w	COPJMP1,$0000
LogoCop:					; the lines
	dc.w	$7407,$fffe			; wait line 116
	dc.w	DIWSTRT,$2c83
	dc.w	DIWSTOP,$2cc1
	dc.w	COLOR00,$0000
	dc.w	BPLCON0,$0200			; 0 bitplanes
	dc.w	DDFSTRT,$0038
	dc.w	DDFSTOP,$00d0
	dc.w	BPLCON1,$0002
	dc.w	BPLCON2,$0000
	dc.w	BPL1MOD,$0000
	dc.w	BPL2MOD,$0000
	dc.w	COLOR01
LogoLineCol1:
	dc.w	$0000
	dc.w	COLOR02
LogoLineCol2:
	dc.w	$0000
	dc.w	COLOR03
LogoLineCol3:
	dc.w	$0000
	dc.w	BPL1PTH,$0007
	dc.w	BPL2PTH,$0007
	dc.w	BPL1PTL
LogoPl1:
	dc.w	$cdb0
	dc.w	BPL2PTL
LogoPl2:
	dc.w	$cdd8
	dc.w	$7507,$fffe			; wait line 117
	dc.w	BPLCON0,$2200			; 2 bitplanes
	dc.w	$ffe1,$fffe			; wait line 255
	dc.w	$1307,$fffe			; wait line 19
	dc.w	BPLCON0,$0200			; 0 bitplanes
	dc.w	COPJMP1,$0000
LogoPts:
	dc.l	$00000000
LogoLnes:
	dc.l	$00000000
LogoXY:						; x,y on the screen, 100 points
	ds.w	200
