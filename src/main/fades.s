*----------------------------------------------------------------------
* fades.s - colour fades
*----------------------------------------------------------------------

*----------------------------------------------------------------------------
* Move colour d0 one step towards colour d1, r g and b one by one.
*----------------------------------------------------------------------------
FadeColour:
	movem.l	d2-d3,-(sp)
	move.w	d0,d2
	move.w	d1,d3
	lsr.w	#8,d3				; red
	lsr.w	#8,d2
	cmp.b	d3,d2
	bmi.s	.skip
	beq.s	.skip2
	subi.w	#$200,d0
.skip
	addi.w	#$100,d0
.skip2
	move.b	d0,d2				; green
	move.b	d1,d3
	andi.w	#$f0,d2
	andi.w	#$f0,d3
	cmp.w	d3,d2
	bmi.s	.skip3
	beq.s	.skip4
	subi.b	#32,d0
.skip3
	addi.b	#16,d0
.skip4
	move.b	d0,d2				; blue
	move.b	d1,d3
	andi.b	#$f,d2
	andi.b	#$f,d3
	cmp.b	d3,d2
	bmi.s	.skip5
	beq.s	.skip6
	subi.b	#2,d0
.skip5
	addi.b	#1,d0
.skip6
	movem.l	(sp)+,d2-d3
	rts

PanelFadeNow:
	cmpi.b	#1,FadeCnt
	beq.s	DoPanelFade
	rts

*----------------------------------------------------------------------------
* Script command 2: fade the panel picture in.
*----------------------------------------------------------------------------
PanelFade:
	subi.b	#1,FadeCnt			; every 2nd frame
	bne.s	PanelFadeRts
	move.b	#2,FadeCnt

DoPanelFade:
	move.l	PanelPalPtr,a0
	lea	PanelCols,a1
	move.w	#30,d7
.loop
	move.w	(a0)+,d1
	move.w	(a1),d0
	bsr.w	FadeColour
	move.w	d0,(a1)
	addq.w	#4,a1
	dbf	d7,.loop

PanelFadeRts:
	rts
PanelPalPtr:
	dc.l	PanelPal
PanelPal:
	dc.w	$0eb9,$0ea7,$0d96,$0d85,$0d71,$0c61,$0b51,$0941
	dc.w	$0831,$0721,$0621,$0521,$0622,$0735,$0846,$0947
	dc.w	$0224,$0325,$0436,$0547,$0658,$0769,$087a,$098a
	dc.w	$0a9b,$0bac,$0cbd,$0dce,$0edf,$0fef,$0fff
PanelPal2:					; not used: only the last 15 colours
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0224,$0325,$0436,$0547,$0658,$0769,$087a,$098a
	dc.w	$0a9b,$0bac,$0cbd,$0dce,$0edf,$0fef,$0fff

*----------------------------------------------------------------------------
* Script command 3 and 4: fade the bars to the next colour set.
*----------------------------------------------------------------------------
BarFade:
	subi.b	#1,FadeCnt
	bne.s	.skip
	move.b	#2,FadeCnt
	lea	BarPal,a0
	move.w	BarSet,d0			; set number * 16
	lsl.w	#4,d0
	add.w	d0,a0
	lea	BarCols,a1
	lea	BarCols2,a2
	move.w	#7,d7
.loop
	move.w	(a0)+,d1			; 8 lines, above and below
	move.w	(a1),d0
	bsr.w	FadeColour
	move.w	d0,(a1)
	move.w	d0,(a2)
	addq.w	#8,a1
	addq.w	#8,a2
	dbf	d7,.loop
.skip
	rts
BarSet:
	dc.w	$ffff
BarPal:						; 4 sets
	dc.w	$0335,$0558,$0335,$0224,$0113,$0031,$0062,$00a6
	dc.w	$0446,$0668,$0aab,$0ddd,$09ca,$0887,$0755,$0624
	dc.w	$0ab1,$0771,$0340,$0230,$0120,$0232,$0463,$0796
	dc.w	$0008,$044c,$033a,$0008,$0800,$0a33,$0c44,$0800
ScrollSrc:
	dc.l	ScrollScr1
ScrollDst:
	dc.l	ScrollScr2
ScrollBufs:
	dc.l	ScrollScr1
ScrollBuf2:
	dc.l	ScrollScr2
ScrollPtr:
	dc.l	ScrollText
WaitCnt:					; word!
	dc.b	$00
WaitLow:
	dc.b	$01
FadeCnt:
	dc.w	$0102
