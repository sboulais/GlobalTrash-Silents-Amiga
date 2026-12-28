*----------------------------------------------------------------------
* script.s - the script
*----------------------------------------------------------------------

*----------------------------------------------------------------------------
* Read the next command when the time is out. The parts are called directly
* and come back when they are finished, the fades are put into the interrupt.
*----------------------------------------------------------------------------
Script:
	subq.w	#1,WaitCnt			; still waiting?
	bne.w	ScriptRts

ScriptNext:
	move.l	ScriptPtr,a0
.loop
	move.b	(a0)+,d0
	bne.s	.skip
	move.l	#ScriptEnd,a0			; end: use the last wait forever
	bra.s	.loop
.skip
	move.l	a0,ScriptPtr
	cmpi.b	#1,d0				; 1: wait, 2 bytes
	bne.s	ScriptCmd
	move.b	(a0)+,WaitCnt
	move.b	(a0)+,WaitLow
	move.l	a0,ScriptPtr
	bra.w	ScriptRts

ScriptCmd:
	cmpi.b	#2,d0				; 2: fade in panel
	beq.w	CmdPanelIn
	cmpi.b	#3,d0				; 3: next bars
	beq.w	CmdBars
	cmpi.b	#4,d0				; 4: bars again (not used)
	beq.w	CmdBarsAgain
	cmpi.b	#5,d0				; 5: transparent sphere
	beq.w	CmdDots
	cmpi.b	#6,d0				; 6: spaceship
	beq.w	CmdShip
	cmpi.b	#7,d0				; 7: vector bobs
	beq.w	CmdBobs
	cmpi.b	#8,d0				; 8: one page of text
	beq.w	CmdText
	cmpi.b	#9,d0				; 9: the same (not used)
	beq.w	CmdText2
	cmpi.b	#10,d0				; $a: THE END
	beq.w	CmdEnd
	cmpi.b	#11,d0				; $b: rotating logo
	beq.w	CmdLogo
	cmpi.b	#12,d0				; $c: plasma
	beq.w	CmdPlasma
	cmpi.b	#14,d0				; $e: page of text, load next file
	beq.w	CmdTextLoad
	cmpi.b	#16,d0				; $10: tsl logo
	beq.w	CmdTsl
	cmpi.b	#54,d0				; $36: big picture
	beq.w	CmdPicture
	cmpi.b	#100,d0				; $64: vectors
	beq.w	CmdVectors
	cmpi.b	#$80,d0				; $80: fade panel out
	beq.w	CmdOut
	cmpi.b	#$81,d0				; $81: fade panel in
	beq.w	CmdIn
	cmpi.b	#$82,d0				; $82: panel slides up (not used)
	beq.w	CmdSlideUp
	cmpi.b	#$83,d0				; $83: panel slides down (not used)
	beq.w	CmdSlideDown
	cmpi.b	#$ff,d0				; $ff: stop the fade
	beq.w	CmdStop
	move.w	#1,WaitCnt			; unknown: try the next one

ScriptRts:
	rts

CmdPanelIn:
	move.l	#PanelFade,IrqJump
	bra.w	ScriptNext

CmdBars:
	addi.w	#1,BarSet
	move.l	#BarFade,IrqJump
	bra.w	ScriptNext

CmdBarsAgain:
	move.l	#BarFade,IrqJump		; never used
	bra.w	ScriptNext

CmdDots:
	bsr.w	Dots
	move.w	#1,WaitCnt
	bra.w	ScriptNext

CmdShip:
	bsr.w	Ship
	move.w	#1,WaitCnt
	bra.w	ScriptNext

CmdBobs:
	move.b	#0,TextState
	bsr.w	Bobs
	move.w	#1,WaitCnt
	bra.w	ScriptNext

CmdText:
	move.b	#0,TextState
	bsr.w	TextPage
	move.w	#1,WaitCnt
	bra.w	ScriptNext

CmdText2:
	move.b	#0,TextState			; never used
	bsr.w	TextPage
	move.w	#1,WaitCnt
	bra.w	ScriptNext

CmdEnd:
	bra.w	EndPart

CmdLogo:
	bsr.w	Logos
	move.w	#1,WaitCnt
	bra.w	ScriptNext

CmdPlasma:
	bsr.w	Plasma
	move.w	#1,WaitCnt
	bra.w	ScriptNext

CmdTextLoad:
	move.b	#0,TextState
	bsr.w	TextLoad
	move.w	#1,WaitCnt
	bra.w	ScriptNext

CmdTsl:
	bsr.w	DoTsl
	bra.w	ScriptNext

CmdStop:
	move.l	#DoNothing,IrqJump
	bra.w	ScriptNext

CmdPicture:
	bsr.w	DoPicture
	bra.w	ScriptNext

CmdVectors:
	bsr.w	DoVectors
	bra.w	ScriptNext

CmdOut:
	move.l	#PanelOut,IrqJump
	move.l	#PanelPal,PanelPalPtr
	bra.w	ScriptNext

CmdIn:
	addi.w	#1,BarSet
	move.l	#PanelIn,IrqJump
	bra.w	ScriptNext

CmdSlideUp:
	move.l	#PanelUp,IrqJump		; never used
	bra.w	ScriptNext

CmdSlideDown:
	addi.w	#1,BarSet			; never used
	move.l	#PanelDown,IrqJump
	bra.w	ScriptNext

DoPicture:
	move.l	#IrqPicture,VEC_LEVEL3.w	; it needs the whole screen, no scroller
	jsr	PicturePart			; loaded from disk
	move.l	#IrqMain,VEC_LEVEL3.w
	move.l	#PanelCop,COP1LC(a6)		; panel back
	rts

*----------------------------------------------------------------------------
* Never used by the script, but it works: the panel slides up and
* disappears. The bars and the start of copper list 2 are moved one line up
* every frame.
*----------------------------------------------------------------------------
PanelUp:
	subq.b	#1,BarPos			; end of the panel
	subq.b	#1,EmptyCop			; start of the part's screen
	lea	BarCols+2,a0
	move.w	#6,d7
.loop
	subq.b	#1,(a0)
	addq.w	#8,a0
	dbf	d7,.loop
	clr.w	-2(a0)				; last bar is black
	cmpi.w	#32,WaitCnt			; last 32 frames: fade, too
	bpl.w	.skip
	eori.b	#1,SlideToggle
	beq.w	.skip
	bsr.w	PanelOut
.skip
	rts
SlideToggle:
	dc.w	$00ff

*----------------------------------------------------------------------------
* ..and comes back again
*----------------------------------------------------------------------------
PanelDown:
	cmpi.b	#108,BarPos
	beq.w	.skip
	addq.b	#1,EmptyCop
	addq.b	#1,BarPos
	lea	BarCols+2,a0
	move.w	#6,d7
.loop
	addq.b	#1,(a0)
	addq.w	#8,a0
	dbf	d7,.loop
.skip
	bsr.w	PanelIn
	rts
	dc.w	$0000

PanelIn:
	bsr.w	BarFade
	bsr.w	PanelFadeNow			; panel and bars
	lea	ScrTopCol,a0			; scroll text
	lea	ScrollPal,a1
	move.w	(a1)+,d1
	move.w	(a0),d0
	bsr.w	FadeColour
	move.w	d0,(a0)
	move.w	d0,4(a0)
	lea	ScrCols,a0
	move.w	#13,d7
.loop
	move.w	(a0),d0
	move.w	(a1)+,d1
	bsr.w	FadeColour
	move.w	d0,(a0)
	move.w	d0,4(a0)
	move.w	8(a0),d0
	move.w	(a1)+,d1
	bsr.w	FadeColour
	move.w	d0,8(a0)
	add.w	#16,a0
	dbf	d7,.loop
	rts
ScrollPal:
	dc.w	$0548,$0769,$0224,$098a,$0325,$0bac,$0436
	dc.w	$0dce,$0547,$0fef,$0547,$0fff,$0547,$0fff
	dc.w	$0547,$0fef,$0547,$0dce,$0547,$0bac,$0547
	dc.w	$098a,$0547,$0769,$0436,$0548,$0325,$0000
	dc.w	$0224
