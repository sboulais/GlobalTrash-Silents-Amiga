*----------------------------------------------------------------------
* main.s - start and "and finally..."
*----------------------------------------------------------------------

TheEnd:
	move.l	#$7fff7fff,CUSTOM+INTENA	; all interrupts off
	move.w	#$7ff,CUSTOM+DMACON		; and dma
	move.w	#0,CUSTOM+COLOR00
	lea	TheEnd(pc),a0			; pc relative: we are at $3c000 now
	move.l	#TheEnd,a1
	move.w	#$100,d7			; move the first part..
	move.w	#$e49c,d6
.loop
	move.l	(a0)+,(a1)+
	dbf	d7,.loop
	jmp	EndCopy				; ..and continue in the copy, because this code..

EndCopy:
	move.l	(a0)+,(a1)+			; ..is overwritten by the rest (source and destination overlap)
	dbf	d6,EndCopy
	movem.l	EndRegs,d0-d7/a0-a6		; clear the registers
	lea	CUSTOM,a6
	bsr.w	mt_init				; new song
	move.l	#IrqEnd,Vec_Level3
	move.l	#FinCop,COP1LC(a6)
.loop
	cmpi.b	#$38,VHPOSR(a6)			; line 312
	bne.s	.loop
	tst.b	5(a6)
	beq.s	.loop
	move.w	#$83f0,DMACON(a6)		; enable DISK+SPRITE+BLITTER+COPPER+BITPLANE+MASTER
	move.w	d0,COPJMP1(a6)
	move.w	#$c020,INTENA(a6)		; enable VERTB+INTEN
	bsr.w	FinTextIn			; text in
	bsr.w	UnpackAnim			; unpack the pictures
	bsr.w	FinTextOut			; text out
	move.l	#BallCop,COP1LC(a6)		; now the balls
.loop2
	cmpi.b	#$38,VHPOSR(a6)
	bne.s	.loop2
	tst.b	5(a6)
	beq.s	.loop2
	bsr.w	Balls
	bsr.w	Credits				; credits, until the song is faded out
	jmp	Vec_Reset			; reset

WaitFrame:
	cmpi.b	#$38,VHPOSR(a6)
	bne.s	WaitFrame
	tst.b	5(a6)
	beq.s	WaitFrame
.loop
	cmpi.b	#$ff,VHPOSR(a6)			; one more wait, or a fast routine sees the same line two times
	bne.s	.loop
	rts

FinTextIn:
	move.w	#16,d6				; 17 steps
.loop
	bsr.w	WaitFrame
	lea	FinPal,a0
	lea	FinCols,a1			; 3 colours
	move.w	#2,d7
.loop2
	move.w	(a0)+,d1
	move.w	(a1),d0
	bsr.w	FadeColour
	move.w	d0,(a1)
	addq.w	#4,a1
	dbf	d7,.loop2
	dbf	d6,.loop
	rts

FinTextOut:
	move.w	#16,d6
.loop
	bsr.w	WaitFrame
	lea	FinCols,a1
	move.w	#2,d7
	clr.w	d1
.loop2
	move.w	(a1),d0
	bsr.w	FadeColour
	move.w	d0,(a1)
	addq.w	#4,a1
	dbf	d7,.loop2
	dbf	d6,.loop
	rts
FinCop:
	dc.w	SPR0PTH,$0000
	dc.w	SPR0PTL,$0000
	dc.w	SPR1PTH,$0000
	dc.w	SPR1PTL,$0000
	dc.w	SPR2PTH,$0000
	dc.w	SPR2PTL,$0000
	dc.w	SPR3PTH,$0000
	dc.w	SPR3PTL,$0000
	dc.w	SPR4PTH,$0000
	dc.w	SPR4PTL,$0000
	dc.w	SPR5PTH,$0000
	dc.w	SPR5PTL,$0000
	dc.w	SPR6PTH,$0000
	dc.w	SPR6PTL,$0000
	dc.w	SPR7PTH,$0000
	dc.w	SPR7PTL,$0000
	dc.w	DIWSTRT,$a581
	dc.w	DIWSTOP,$b3c1
	dc.w	DDFSTRT,$0038
	dc.w	DDFSTOP,$00d0
	dc.w	BPLCON0,$2200			; 2 bitplanes
	dc.w	BPLCON1,$0000
	dc.w	BPLCON2,$0000
	dc.w	BPL1MOD,$0028
	dc.w	BPL2MOD,$0028
	dc.w	COLOR00,$0000
	dc.w	COLOR01
FinCols:
	dc.w	$0000
	dc.w	COLOR02,$0000
	dc.w	COLOR03,$0000
	dc.w	BPL1PTH,FinGfx>>16,BPL1PTL,FinGfx&$ffff
	dc.w	BPL2PTH,(FinGfx+40)>>16,BPL2PTL,(FinGfx+40)&$ffff
	dc.w	$ffff,$fffe			; end of list
	dc.w	BLTDDAT
FinPal:
	dc.w	$0cde,$09ab,$0567
FinGfx:
	incbin	"data/gfx/andfinally_320x14x2.raw"	; 1120 bytes

*----------------------------------------------------------------------------
* Nobody uses this one. It clears everything but the vertical blank.
*----------------------------------------------------------------------------
IrqOther:
	move.l	d0,-(sp)
	move.w	INTREQR(a6),d0
	andi.w	#$5fdf,d0
	move.w	d0,INTREQ(a6)
	move.l	(sp)+,d0
	rte
	dc.w	$0000,$0000			; not used

IrqEnd:
	btst.b	#5,$1f(a6)
	beq.s	.skip
	movem.l	d0-d7/a0-a6,-(sp)		; music
	move.w	#$20,INTREQ(a6)			; clear requests VERTB
	bsr.w	mt_music
	movem.l	(sp)+,d0-d7/a0-a6
.skip
	rte
EndRegs:					; cleared registers
	ds.w	39
