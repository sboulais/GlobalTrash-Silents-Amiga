*----------------------------------------------------------------------
* rubber.s - copy, rotate and the copperlist
*----------------------------------------------------------------------

*----------------------------------------------------------------------------
* Copy and fill in the same blit, from the last word and backwards.
*----------------------------------------------------------------------------
CubeCopy:
	lea	WorkScrEnd,a0
	move.l	RingPtr,a1			; to the picture in the ring
	add.l	#$ffe,a1
.wblit
	btst.b	#14,DMACONR(a6)
	bne.s	.wblit
	move.l	#$9f00012,BLTCON0(a6)		; D=A, exclusive fill, descending
	move.l	#$ffffffff,BLTAFWM(a6)
	move.l	a0,BLTAPT(a6)
	move.l	a1,BLTDPT(a6)
	move.w	#$20,BLTAMOD(a6)
	move.w	#0,BLTDMOD(a6)
	move.w	#$4008,BLTSIZE(a6)		; 256 lines, 8 words
	rts

CubeRotate:
	move.l	CubePoints,a0
	lea	Points2D,a1
	lea	CubeSinCos,a2
	move.w	(a0)+,d7
.loop
	movem.w	(a0)+,d0-d2			; around x
CubeAngX	equ	*+4			; patched by the program
	movem.w	0(a2),d3-d4
	move.w	d2,d5
	move.w	d1,d6
	muls.w	d3,d6
	muls.w	d4,d2
	sub.l	d6,d2
	asr.l	#8,d2
	muls.w	d3,d5
	muls.w	d4,d1
	add.l	d5,d1
	asr.l	#8,d1
CubeAngY	equ	*+4			; patched by the program
	movem.w	0(a2),d3-d4			; around y
	move.w	d0,d6
	move.w	d2,d5
	muls.w	d3,d2
	muls.w	d4,d0
	sub.l	d2,d0
	asr.l	#8,d0
	muls.w	d3,d6
	muls.w	d4,d5
	add.l	d6,d5
	asr.l	#8,d5
CubeAngZ	equ	*+4			; patched by the program
	movem.w	0(a2),d3-d4			; around z
	move.w	d0,d2
	move.w	d1,d6
	muls.w	d3,d1
	muls.w	d4,d0
	sub.l	d1,d0
	muls.w	d3,d2
	muls.w	d4,d6
	add.l	d2,d6
	asr.l	#2,d0				; perspective
	asr.l	#2,d6
	asr.l	#1,d5
CubeDist	equ	*+2			; patched by the program
	addi.w	#$30ea,d5
	divs.w	d5,d0
	divs.w	d5,d6
	addi.w	#64,d0				; middle of the screen
	move.w	d0,(a1)+
	move.w	d6,(a1)+
	dbf	d7,.loop
	rts
CubeOctants:
	dc.b	$0f,$0b,$07,$03,$1f,$17,$1b,$13
CubePoints:
	dc.l	$00000000
CubePolys:
	dc.l	$00000000
CubeNew:					; end of the lists, they grow downwards
	dc.l	LineBuf1
CubeNew2:
	dc.l	LineBuf2
CubeOld:
	dc.l	LineBuf1
CubeOld2:
	dc.l	LineBuf2
RingPtr:					; newest picture
	dc.l	Ring
CubeModulo:
	dc.w	$0000
CubePlanes:
	dc.w	$0000
CubeMulPtr:
	dc.l	$00000000
CubeObject:
	dc.l	$00000000

*----------------------------------------------------------------------------
* This makes the rubber. For all 128 lines: find the old picture and
* the colours it had.
*----------------------------------------------------------------------------
CubeCopper:
	move.l	RingPtr,d0
	lea	CubeCopList+6,a0
	lea	LineBuf2,a1
	move.l	ColPtr,a2
	move.w	#127,d7
	clr.l	d2
.loop
	move.l	a2,a3				; n pictures old..
	move.l	d0,d1
	clr.l	d2
	move.w	(a1)+,d2
	move.w	d2,d3
	lsl.l	#8,d2				; ..is n*$1000 bytes
	lsl.l	#4,d2
	add.l	d2,d1
	cmpi.l	#RingEnd,d1			; end of the ring?
	bmi.s	.skip
	subi.l	#$39000,d1
.skip
	move.w	d1,4(a0)			; pointers for 2 planes
	addi.w	#16,d1
	move.w	d1,$c(a0)
	swap	d1
	move.w	d1,(a0)
	move.w	d1,8(a0)
	move.w	d3,d2				; n*6 for the colours
	lsl.w	#2,d2
	lsl.w	#1,d3
	add.w	d2,d3
	add.w	d3,a3
	cmp.l	#ColRingEnd,a3
	bmi.s	.skip2
	sub.w	#$156,a3
.skip2
	move.w	(a3)+,$10(a0)			; the 3 colours
	move.w	(a3)+,$14(a0)
	move.w	(a3)+,$18(a0)
	addi.w	#32,d0				; next line
	add.w	#32,a0
	dbf	d7,.loop
	rts

*----------------------------------------------------------------------------
* How old is each line? sine + sine, 1 to 57 pictures.
*----------------------------------------------------------------------------
CubeSine:
SineSpd1	equ	*+2			; patched by the program
	addi.w	#0,SinePos1
SineSpd2	equ	*+2			; patched by the program
	addi.w	#0,SinePos2
	movem.w	SinePos1,d0-d1
	lea	CubeSinCos,a0
	lea	LineBuf2,a1
	move.w	#127,d7
.loop
	addi.w	#16,d0				; next line
	addi.w	#16,d1
	andi.w	#$ffc,d0
	andi.w	#$ffc,d1
	clr.l	d2				; add the two
	move.w	0(a0,d0.w),d2
	add.w	0(a0,d1.w),d2
	addi.w	#$200,d2			; only positive
	divu.w	#18,d2				; 0-56
	addi.w	#1,d2
	move.w	d2,(a1)+
	dbf	d7,.loop
	move.b	#34,CubeCon0			; now there is something to show: 2 bitplanes on
	rts
CubeSinCos:					; sin,cos.. 256 = 1.0
	incbin	"data/tables/sincos_1024x2w.bin"	; 4096 bytes
