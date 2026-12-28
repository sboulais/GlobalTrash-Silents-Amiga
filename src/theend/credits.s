*----------------------------------------------------------------------
* credits.s - credits and stars
*----------------------------------------------------------------------

Credits:
	bsr.s	CredInit
	bra.w	CredMain

CredInit:
	move.l	#-1,StarBuf1			; both star lists are empty
	move.l	#-1,StarBuf2
	lea	StarZ,a0			; 1/z
	move.w	#$1000,d7
	move.w	#$800,d0
.loop
	move.l	#$150000,d1
	divs.w	d0,d1
	move.w	d1,(a0)+
	addi.w	#1,d0
	dbf	d7,.loop
	bsr.w	StarRandom			; random stars
	lea	StarClr,a0			; clear the screen
	move.w	#$3fff,d7
.loop2
	clr.l	(a0)+
	dbf	d7,.loop2
	lea	StarY,a0			; y*126. Outside the screen it is 0..
	move.w	#135,d6
	move.w	#0,d0
.loop3
	move.w	d0,(a0)+
	dbf	d6,.loop3
	move.w	#$100,d7			; 257 lines
.loop4
	addi.w	#126,d0
	move.w	d0,(a0)+
	dbf	d7,.loop4
	addi.w	#126,d0				; ..at the bottom it is one line under the screen. These 136 words
	move.w	#135,d6				; are too many, they run into the first 17 words of StarZ
.loop5
	move.w	d0,(a0)+
	dbf	d6,.loop5
	rts

IrqCredits:
	btst.b	#5,$1f(a6)
	beq.s	.skip
	movem.l	d0-d7/a0-a6,-(sp)
	move.w	#$20,INTREQ(a6)			; everything is made here in the interrupt
	bsr.w	mt_music			; music
	bsr.w	StarSwap			; swap screens
	bsr.w	FadeLines			; fade in one text line
	bsr.w	StarClear			; remove old stars
	bsr.w	Stars				; new stars
	move.b	#1,CredFlag
	movem.l	(sp)+,d0-d7/a0-a6
.skip
	rte
CredFlag:
	dc.b	$00
	dc.b	$1a

CredMain:
	move.l	#IrqCredits,Vec_Level3
	move.l	#CredCop,COP1LC(a6)
	move.w	#$85f0,DMACON(a6)		; enable DISK+SPRITE+BLITTER+COPPER+BITPLANE+BLITHOG
	move.w	#$c020,INTENA(a6)		; enable VERTB+INTEN

CredPage:
	move.w	#700,PageTime			; a page stays for 700 frames
	move.w	#50,FadeWait			; wait 50 frames before the first line
	move.w	#14,FadeCount
	move.l	#LineCops0,FadeLinePtr		; first line - 1
	bsr.w	WritePage			; write the text

CredWait:
	tst.b	CredFlag
	beq.s	CredWait
	clr.b	CredFlag
	subq.w	#1,PageTime
	bne.s	CredWait
	bsr.s	CredOut				; right button is not pressed? then fade out
	subq.w	#1,PagesLeft			; 3 pages
	bne.s	CredPage
	clr.b	CredFlag			; wait 100 frames
	move.w	#100,d6
.loop
	tst.b	CredFlag
	beq.s	.loop
	clr.b	CredFlag
	dbf	d6,.loop
.loop2
	cmpi.b	#$c,VHPOSR(a6)			; now the stars, every second frame
	bne.s	.loop2
	eori.b	#1,StarToggle
	beq.s	.loop2
	lea	StarCols,a0
	clr.w	d1
	move.w	#6,d7
.loop3
	move.w	(a0),d0
	bsr.w	FadeColour
	move.w	d0,(a0)
	addq.w	#4,a0
	dbf	d7,.loop3
	subq.b	#1,StarSteps
	bne.s	.loop2
.loop4
	cmpi.b	#$e,VHPOSR(a6)			; and the song: 64 steps, 3 frames each
	bne.s	.loop4
.loop5
	cmpi.b	#$d,VHPOSR(a6)
	bne.s	.loop5
.loop6
	cmpi.b	#$c,VHPOSR(a6)
	bne.s	.loop6
	subi.w	#1,mt_master
	bne.s	.loop4
	rts

CredOut:
	btst.b	#2,CUSTOM+POTGOR		; right mouse button: wait
	beq.w	CredOut
	move.b	#16,TextSteps
.loop
	tst.b	CredFlag			; 16 steps, 2 frames each
	beq.s	.loop
	clr.b	CredFlag
.loop2
	tst.b	CredFlag
	beq.s	.loop2
	clr.b	CredFlag
	lea	LineCops,a0
	clr.w	d1
	move.w	#19,d7				; 20 lines, 3 colours
.loop3
	move.w	(a0),d0
	bsr.w	FadeColour
	move.w	d0,(a0)
	addq.w	#4,a0
	move.w	(a0),d0
	bsr.w	FadeColour
	move.w	d0,(a0)
	addq.w	#4,a0
	move.w	(a0),d0
	bsr.w	FadeColour
	move.w	d0,(a0)
	move.w	#0,4(a0)			; bplcon2: stars in front again
	add.w	#12,a0
	dbf	d7,.loop3
	subq.b	#1,TextSteps
	bne.s	.loop
	rts
StarToggle:
	dc.w	$0001
PageTime:
	dc.w	$01f4
StarSteps:
	dc.b	$24
TextSteps:
	dc.b	$12

*----------------------------------------------------------------------------
* Random numbers: 8 words, each one is changed by the next.
* BUG: this makes 384 words = 128 stars, but we use 200 = 600 words. The last
* 72 stars are whatever was in the memory, and that looks fine too.
*----------------------------------------------------------------------------
StarRandom:
	move.w	#$17f,d7
	lea	StarPoints,a0
.loop
	move.w	Seeds+2,d0
	add.w	d0,Seeds
	move.w	Seeds+4,d0
	add.w	d0,Seeds+2
	move.w	Seeds+6,d0
	sub.w	d0,Seeds+4
	move.w	Seeds+8,d0
	sub.w	d0,Seeds+6
	move.w	Seeds+10,d0
	add.w	d0,Seeds+8
	move.w	Seeds+12,d0
	add.w	d0,Seeds+10
	move.w	Seeds+14,d0
	add.w	d0,Seeds+12
	move.w	Seeds,d0
	sub.w	d0,Seeds+14
	move.w	d0,(a0)+
	dbf	d7,.loop
	rts
Seeds:
	dc.w	$e577,$6dc8,$4793,$d5e1,$d609,$ffce,$2162,$205f

*----------------------------------------------------------------------------
* 200 stars in 3d. No rotation: x,y,z are bytes, so when we add the movement
* they come back on the other side by themselves. The movement is
* written into the 3 addi.b.
* The screen has 3 bitplanes. With 1 to 3 bits in different planes we get 7
* colours: the nearer the brighter.
*----------------------------------------------------------------------------
Stars:
	lea	Sine,a0
	move.l	a1,a5
	lea	StarAngles,a1
	addi.w	#8,(a1)				; x = sine + sine
	move.w	(a1)+,d0
	addi.w	#6,(a1)
	move.w	(a1)+,d1
	andi.w	#$ffe,d0
	move.w	0(a0,d0.w),d0
	andi.w	#$ffe,d1
	add.w	0(a0,d1.w),d0
	lsr.w	#6,d0
	move.w	d0,StarAddX
	clr.l	d0				; y
	addi.w	#8,(a1)
	move.w	(a1)+,d0
	subi.w	#4,(a1)
	move.w	(a1)+,d1
	andi.w	#$ffe,d0
	move.w	0(a0,d0.w),d0
	andi.w	#$ffe,d1
	add.w	0(a0,d1.w),d0
	lsr.w	#6,d0
	move.w	d0,StarAddY
	clr.l	d0				; z
	subi.w	#6,(a1)
	move.w	(a1)+,d0
	subi.w	#4,(a1)
	move.w	(a1)+,d1
	andi.w	#$ffe,d0
	move.w	0(a0,d0.w),d0
	andi.w	#$ffe,d1
	add.w	0(a0,d1.w),d0
	lsr.w	#6,d0
	move.w	d0,StarAddZ
	lea	StarPoints,a0			; go
	lea	StarYMid,a1
	move.l	StarScrB,a2			; hidden screen
	add.w	#20,a2				; 336 dots wide, 320 to see: 20 bytes to the middle
	move.l	StarList,a4
	lea	StarZ,a5
	add.w	#$1000,a5
	move.w	#199,d7

StarLoop:
	movem.w	(a0)+,d0-d2
StarAddX	equ	*+2			; patched by the program
	addi.b	#0,d0
StarAddY	equ	*+2			; patched by the program
	addi.b	#0,d1
StarAddZ	equ	*+2			; patched by the program
	addi.b	#0,d2
	ext.w	d0
	ext.w	d1
	ext.w	d2
	lsl.w	#5,d2				; z*32 is the offset in the 1/z table
	muls.w	0(a5,d2.w),d0			; perspective
	muls.w	0(a5,d2.w),d1
	lsr.l	#Vec_Reset,d0
	lsr.l	#Vec_Reset,d1
	lsr.l	#1,d0
	andi.b	#$fe,d1				; y*2
	move.w	0(a1,d1.w),d1			; clip with the table: 0 = outside
	tst.w	d1
	beq.s	StarNext
	move.b	d0,d3
	asr.w	#3,d0
	add.w	d0,d1
	move.l	a2,a3
	add.w	d1,a3
	eori.b	#7,d3				; bit number
	cmpi.w	#$124,d2			; which planes?
	bpl.s	StarNear
	bset.b	d3,$54(a3)
	cmpi.w	#$fc92,d2
	bpl.s	StarMid
	bset.b	d3,$2a(a3)
	cmpi.w	#$fa49,d2
	bpl.s	StarNext
	bset.b	d3,0(a3)

StarNext:
	move.l	a3,(a4)+			; remember it for StarClear
	dbf	d7,StarLoop
	move.l	#-1,(a4)+
	rts

StarMid:
	cmpi.w	#$fedb,d2
	bpl.s	StarNext
	bset.b	d3,0(a3)
	bra.s	StarNext

StarNear:
	cmpi.w	#$5b6,d2
	bpl.s	StarNear2
	bset.b	d3,$2a(a3)
	cmpi.w	#$36d,d2
	bpl.s	StarNext

StarNear2:
	bset.b	d3,0(a3)
	bra.s	StarNext
	rts

StarClear:
	move.l	StarList2,a0
	move.l	#-1,d0				; end of list?
.loop
	move.l	(a0)+,a1
	cmp.l	d0,a1
	beq.s	.skip
	clr.b	(a1)				; clear the byte in all 3 planes
	clr.b	$2a(a1)
	clr.b	$54(a1)
	bra.s	.loop
.skip
	move.l	StarList,d0			; swap lists
	move.l	StarList2,StarList
	move.l	d0,StarList2
	rts
StarAngles:
	dc.w	$0500,$0700,$0200,$0c00,$0a00,$0300
StarList:
	dc.l	StarBuf1
StarList2:
	dc.l	StarBuf2

StarSwap:
	move.l	StarScr,d0
	move.l	StarScrB,StarScr
	move.l	d0,StarScrB
	addi.w	#126,d0				; first line under the text screen: one line down
	move.w	d0,StarPl1Lo
	swap	d0
	move.w	d0,StarPl1Hi
	swap	d0
	addi.l	#42,d0
	move.w	d0,StarPl2Lo
	swap	d0
	move.w	d0,StarPl2Hi
	swap	d0
	addi.l	#42,d0
	move.w	d0,StarPl3Lo
	swap	d0
	move.w	d0,StarPl3Hi
	rts
StarScr:
	dc.l	StarScr1
StarScrB:
	dc.l	StarScr2
