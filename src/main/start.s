*----------------------------------------------------------------------
* start.s - start, interrupt and trackloader
*----------------------------------------------------------------------

Start:
	movem.l	CleanRegs,d0-d7/a0-a6		; clear all registers
	lea	MainStack,sp
	lea	CUSTOM,a6			; custom chips
	move.l	IrqRTE,ExcRTE			; an rte at $14..
	lea	FirstVec.w,a0			; ..and all vectors from $18 use it
.loop
	move.l	#ExcRTE,(a0)+
	cmp.l	#LastVec,a0
	bne.s	.loop
	bset.b	#1,CIAAPRA			; filter off
	move.l	#$7fff7fff,INTENA(a6)		; interrupts and dma off
	move.w	#$7ff,DMACON(a6)		; disable AUD0+AUD1+AUD2+AUD3+DISK+SPRITE+BLITTER+COPPER+BITPLANE+MASTER+BLITHOG
	lea	MusicMod,a0			; move the module down to $284, now we have 150k
	lea	ModAddr,a1
	move.w	#$92ea,d7
.loop2
	move.l	(a0)+,(a1)+			; of free memory in one piece at the end
	dbf	d7,.loop2
	movem.l	d0-d7/a0-a6,-(sp)		; start the music
	movem.l	CleanRegs,d0-d7/a0-a6
	bsr.w	np_init				; relative branches work here
	movem.l	(sp)+,d0-d7/a0-a6
	move.l	#IrqMusic,VEC_LEVEL3.w
	move.l	#TitleCop,COP1LC(a6)
	move.l	#EmptyCop,COP2LC(a6)
	move.w	d0,COPJMP1(a6)
.loop3
	cmpi.b	#$38,VHPOSR(a6)			; wait for line $38..
	bne.s	.loop3
	tst.b	5(a6)				; ..in the lower half = line 312
	beq.s	.loop3
	move.w	#$83f0,DMACON(a6)		; enable DISK+SPRITE+BLITTER+COPPER+BITPLANE+MASTER
	move.w	#$c020,INTENA(a6)		; vertical blank on
	move.w	#2,COPCON(a6)			; the copper may touch the blitter registers
	bsr.w	Titles				; GLOBAL TRASH BY SILENTS
	move.l	#BlackCop,COP1LC(a6)
	bsr.w	DoCube				; the rubber cube
	move.l	#IrqMain,VEC_LEVEL3.w		; now the real interrupt
	move.l	#PanelCop,COP1LC(a6)		; and the panel

*----------------------------------------------------------------------------
* This is the whole main loop: one step in the script for every frame.
*----------------------------------------------------------------------------
MainLoop:
	tst.b	VBFlag
	beq.s	MainLoop
	bsr.w	Script
	clr.b	VBFlag
	bra.s	MainLoop

IrqMain:
	movem.l	d0-d7/a0-a6,-(sp)
	btst.b	#5,$1f(a6)
	beq.s	.skip
	move.b	#1,VBFlag
	move.w	#$20,INTREQ(a6)			; clear requests VERTB
	bsr.w	Scroller			; scroll text
IrqJump	equ	*+2				; routine of the current part
	jsr	DoNothing			; the part sets its own routine here
	movem.l	CleanRegs,d0-d7/a0-a6
	jsr	np_music			; at last the music
.skip
	movem.l	(sp)+,d0-d7/a0-a6

IrqRTE:
	rte

*----------------------------------------------------------------------------
* The same without scroller, for the big picture
*----------------------------------------------------------------------------
IrqPicture:
	movem.l	d0-d7/a0-a6,-(sp)
	btst.b	#5,$1f(a6)
	beq.s	.skip
	move.b	#1,VBFlag
	move.w	#$20,INTREQ(a6)			; clear requests VERTB
	movem.l	CleanRegs,d0-d7/a0-a6
	jsr	np_music
.skip
	movem.l	(sp)+,d0-d7/a0-a6
	rte

*----------------------------------------------------------------------------
* a6 is 0 here, too: the players don't care
*----------------------------------------------------------------------------
CleanRegs:					; a clean set of d0-d7/a0-a6
	ds.w	30

DoNothing:
	rts
np_master:					; music volume, 0-64
	dc.w	$0040

*----------------------------------------------------------------------------
* The same loader as in the intro, but the motor is switched on and off for
* every file and the list has the cylinder BEFORE the file, because we always
* step first.
*----------------------------------------------------------------------------
LoadNext:
	movem.l	CleanRegs,d0-d7/a0-a5		; all but a6
	bsr.s	MotorOn
	clr.l	d0
	clr.w	d1
	move.l	LoadPtr,a5
	move.b	(a5)+,d0
	bpl.s	.skip
	lea	LoadList,a5
	move.b	(a5)+,d0
.skip
	move.b	(a5)+,d1
	move.l	(a5)+,a1
	bsr.s	SeekCyl
.loop
	bclr.b	#1,CIABPRB
	bsr.w	Step
	addq.b	#1,CurCyl
	bset.b	#2,CIABPRB
	bsr.w	ReadTrack
	bclr.b	#2,CIABPRB
	bsr.w	ReadTrack
	dbf	d1,.loop
	move.l	a5,LoadPtr
	bsr.s	MotorOff
	rts

MotorOn:
	move.b	#$7d,CIABPRB
	move.b	#$75,CIABPRB
	move.w	#$b000,d5			; spin up, ca. 90 ms
	bsr.w	DelayLoop
	rts

MotorOff:
	move.b	#$fd,CIABPRB
	move.b	#$f5,CIABPRB
	rts

SeekCyl:
	move.b	d0,d3
	sub.b	CurCyl,d0
	beq.s	.skip3
	bpl.s	.skip
	bset.b	#1,CIABPRB
	neg.b	d0
	bra.s	.skip2
.skip
	bclr.b	#1,CIABPRB
.skip2
	subq.b	#1,d0
.loop
	bsr.s	Step
	dbf	d0,.loop
	move.b	d3,CurCyl
.skip3
	rts

SeekZero:
	bset.b	#1,CIABPRB			; never called here either
.loop
	btst.b	#4,CIAAPRA
	beq.s	.skip
	bsr.s	Step
	bra.s	.loop
.skip
	move.b	#0,CurCyl
	rts

Step:
	bclr.b	#0,CIABPRB
	bset.b	#0,CIABPRB
.loop
	btst.b	#5,CIAAPRA
	bne.s	.loop
	rts

ReadTrack:
	move.w	#$7f00,ADKCON(a6)
	move.w	#$8500,ADKCON(a6)
	move.l	MFMPtr,DSKPT(a6)
	move.w	#$1002,INTREQ(a6)		; clear requests DSKBLK+DSKSYN
	move.w	#$4489,DSKSYNC(a6)
.loop
	btst.b	#4,INTREQR(a6)
	beq.s	.loop
	move.w	#$4000,DSKLEN(a6)
	move.w	#$9d00,DSKLEN(a6)
	move.w	#$9d00,DSKLEN(a6)
.loop2
	btst.b	#1,$1f(a6)			; the interrupts are running while we wait here
	beq.s	.loop2
	move.l	a1,a0
	move.l	#$55555555,d7
	move.l	MFMPtr,a2
	move.w	#10,d5
.loop3
	cmpi.w	#$4489,(a2)+			; look for sync
	bne.s	.loop3
	cmpi.w	#$4489,(a2)
	bne.s	.skip
	addq.w	#2,a2
.skip
	move.l	(a2),d3
	move.l	4(a2),d4
	and.w	d7,d3
	and.w	d7,d4
	asl.w	#1,d3				; decode the header
	or.w	d4,d3
	asr.w	#8,d3
	move.l	a0,a3
	lsl.w	#8,d3				; sector*512
	lsl.w	#1,d3
	add.w	d3,a3
	lea	$38(a2),a2
	moveq	#127,d6
.loop4
	move.l	$200(a2),d3
	move.l	(a2)+,d4
	and.l	d7,d4
	and.l	d7,d3
	asl.l	#1,d4
	or.l	d3,d4
	move.l	d4,(a3)+
	dbf	d6,.loop4
	dbf	d5,.loop3
	add.l	#$1600,a1			; next track
	rts

DelayLoop:
	subq.w	#1,d5
	bne.s	DelayLoop
	rts
LoadList:					; cyl 35-37: vectors
	dc.b	$22,$02
	dc.l	VectorPart
	dc.b	$25,$05				; cyl 38-43: picture
	dc.l	PicturePart
	dc.b	$2b,$06				; cyl 44-50: spaceship
	dc.l	ShipMasks
	dc.b	$32,$14				; cyl 51-71: the end
	dc.l	LastPart
	dc.b	$ff				; end of list
CurCyl:						; the intro left the head here (34)
	dc.b	$22
LoadPtr:
	dc.l	LoadList
MFMPtr:
	dc.l	MFMBuf
