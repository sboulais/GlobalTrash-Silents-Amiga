*----------------------------------------------------------------------
* callparts.s - small parts and the titles
*----------------------------------------------------------------------

*----------------------------------------------------------------------------
* The rubber cube was assembled at $40000, but there is no free memory
* before the module is moved. So: move it. Backwards, because..
*----------------------------------------------------------------------------
DoCube:
	lea	TitleGfx1+2,a0
	lea	CubePartEnd,a1
	move.w	#$6d8,d7			; ..source and destination overlap? (they don't)
.loop
	move.l	-(a0),-(a1)
	dbf	d7,.loop
	jsr	CubePart			; go
	rts

DoVectors:
	lea	IrqJump,a0			; the part puts its own routine there
	jsr	VectorPart			; loaded from disk
	move.l	#EmptyCop,COP2LC(a6)
	move.l	#DoNothing,IrqJump
	rts

DoTsl:
	lea	TslCode,a0
	lea	PicturePart,a1
	move.l	a1,a2
	move.w	#$7ca,d7
.loop
	move.l	(a0)+,(a1)+
	dbf	d7,.loop
	lea	np_music,a0			; the part calls the music itself
	jsr	(a2)				; go
	move.l	#PanelCop,COP1LC(a6)		; panel back
	rts

*----------------------------------------------------------------------------
* GLOBAL - TRASH - BY - SILENTS, 1 bitplane. Flash and fade to black.
*----------------------------------------------------------------------------
Titles:
	lea	TitleList,a0
.loop
	move.w	#31,d7
.loop2
	lea	TitlePal,a1
.loop3
	tst.b	5(a6)				; wait for line $20
	bne.w	.loop3
	cmpi.b	#$20,VHPOSR(a6)
	bne.w	.loop3
.loop4
	cmpi.b	#$21,VHPOSR(a6)
	bne.w	.loop4
	move.w	(a1)+,TitleCol			; 32 colours
	dbf	d7,.loop3
	move.w	(a0)+,d0			; next picture
	bmi.s	.skip
	move.w	d0,TitlePtHi
	move.w	(a0)+,TitlePtLo
	move.b	(a0)+,TitleStart		; first line
	move.b	(a0)+,TitleStop			; last line
	cmp.l	#TitleEnd,a0			; the last one stays 24 frames only
	bne.s	.loop
	move.w	#23,d7
	bra.s	.loop2
.skip
	rts
TitleList:
	dc.l	TitleGfx2
	dc.b	$7c,$dd
	dc.l	TitleGfx3
	dc.b	$4b,$0d
	dc.l	TitleGfx4
	dc.b	$7c,$dd
TitleEnd:
	dc.w	$ffff
TitlePal:
	dc.w	$0fff,$0fff,$0fff,$0fff,$0fff,$0fff,$0eef,$0eef
	dc.w	$0eef,$0dde,$0dde,$0ccd,$0bbc,$0aab,$099a,$0889
	dc.w	$0778,$0667,$0445,$0334,$0223,$0112,$0001,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
TitleCop:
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
	dc.w	DIWSTRT
TitleStart:
	dc.b	$7c
	dc.b	$81
	dc.w	DIWSTOP
TitleStop:
	dc.b	$dd
	dc.b	$c1
	dc.w	DDFSTRT,$0038
	dc.w	DDFSTOP,$00d0
	dc.w	BPLCON0,$1200			; 1 bitplanes
	dc.w	BPLCON1,$0000
	dc.w	BPLCON2,$0000
	dc.w	BPL1MOD,$0000
	dc.w	BPL2MOD,$0000
	dc.w	COLOR00,$0000
	dc.w	BPL1PTH
TitlePtHi:
	dc.w	$0003
	dc.w	BPL1PTL
TitlePtLo:
	dc.w	$d4ca
	dc.w	COLOR01
TitleCol:
	dc.w	$0fff
	dc.w	$ffff,$fffe			; end of list
	dc.w	$0234,$0245,$0356,$0467,$0578,$079a,$0dcd	; 7 colours, not used (old bobs?)
