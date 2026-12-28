*----------------------------------------------------------------------
* flash.s - colours
*----------------------------------------------------------------------

*----------------------------------------------------------------------------
* Colour 1-7 are the front of the logo and get one colour from the list. Colour
* 8-15 are the back side and get another one, 7 steps later.
*----------------------------------------------------------------------------
TslFlash:
	addi.w	#2,FlashPtr+2			; next colour, low word is enough
	move.l	FlashPtr,a1
	tst.w	(a1)				; end of list?
	bpl.w	.skip
	lea	FlashCols,a0
	move.l	a0,FlashPtr
.skip
	lea	TslCols,a0
	bsr.w	TslNextCol
	move.w	#6,d7				; colour 1-7
.loop
	move.w	d0,(a0)
	addq.w	#4,a0
	dbf	d7,.loop
	bsr.w	TslNextCol			; 7 steps
	bsr.w	TslNextCol
	bsr.w	TslNextCol
	bsr.w	TslNextCol
	bsr.w	TslNextCol
	bsr.w	TslNextCol
	move.w	d0,TslSide			; saved as constant in TslHidden, but not used there
	move.w	d0,TslCols2			; colour 8-15
	move.w	d0,TslCol9
	move.w	d0,TslCol10
	move.w	d0,TslCol11
	move.w	d0,TslCol12
	move.w	d0,TslCol13
	move.w	d0,TslCol14
	move.w	d0,TslCol15
	rts
FlashPtr:
	dc.l	FlashCols
FlashCols:
	dc.w	$0001,$0001,$0001,$0001,$0001,$0001,$0001,$0001
	dc.w	$0001,$0002,$0003,$0004,$0005,$0006,$0007,$0008
	dc.w	$0009,$000a,$0def,$09be,$057c,$035b,$023a,$0129
	dc.w	$0118,$0007,$0006,$0005,$0004,$0003,$0002,$ffff

TslNextCol:
	move.w	(a1)+,d0
	bpl.w	.skip				; end of list?
	lea	FlashCols,a1
	move.w	(a1)+,d0
.skip
	rts
