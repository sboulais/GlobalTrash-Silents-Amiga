*----------------------------------------------------------------------
* intro.s - the intro
*----------------------------------------------------------------------

*----------------------------------------------------------------------------
* Called from the interrupt, so the pictures move while the main program is
* loading. IntroState is counted up when a step is finished:
*   1 fade the text in, wait until the loader has reached cylinder 24
*   2 fade the text out
*   3 make a copy of the logo and change to the big picture
*   4 fade the picture in, let the logo shine
*   5 (set by MainIntro when all is loaded) fade picture and music out
*----------------------------------------------------------------------------
Intro:
	move.b	#1,IntroFrame			; tell MainIntro we have a new frame
	cmpi.b	#1,IntroState
	beq.s	IntroTextIn
	cmpi.b	#2,IntroState
	beq.w	IntroTextOut
	cmpi.b	#3,IntroState
	beq.w	IntroCopy
	cmpi.b	#4,IntroState
	beq.w	IntroShine
	cmpi.b	#5,IntroState
	beq.w	IntroPicOut
	rts

IntroTextIn:
	tst.b	IntroWait			; wait a little first
	beq.s	.skip
	subq.b	#1,IntroWait
	rts
.skip
	lea	TextCopCols,a0			; 4 colours
	lea	TextPal,a1
	move.w	#3,d7
.loop
	move.w	(a1)+,d1
	move.w	(a0),d0
	jsr	FadeColour
	move.w	d0,(a0)
	addq.w	#4,a0
	dbf	d7,.loop
	move.l	#TextCop,COP1LC(a6)		; picture is ready: show it
	cmpi.b	#1,CurSide			; still time to read it?
	bne.s	.skip2
	cmpi.b	#24,CurCyl
	bne.s	.skip2
	move.b	#2,IntroState
.skip2
	rts
IntroFrame:
	dc.b	$00
IntroWait:
	dc.b	$1e
FadeOutCnt:					; 16 steps
	dc.b	$10
	dc.b	$00

IntroTextOut:
	lea	TextCopCols,a0
	move.w	#3,d7
	clr.w	d1
.loop
	move.w	(a0),d0
	jsr	FadeColour
	move.w	d0,(a0)
	addq.w	#4,a0
	dbf	d7,.loop
	subi.b	#1,TextOutCnt			; 16 steps and it is gone
	bne.s	.skip
	move.b	#3,IntroState
.skip
	rts
ShineCnt:
	dc.b	$00
TextOutCnt:
	dc.b	$10

*----------------------------------------------------------------------------
* The logo is in line 72-85 of the picture. The 5 planes are interleaved, so
* one blit of 14*5 = 70 rows takes them all. Keep a clean copy of it.
*----------------------------------------------------------------------------
IntroCopy:
	move.l	#PicGfx+14400,BLTAPT(a6)
	move.l	#LogoCopy,BLTDPT(a6)
	move.l	#$9f00000,BLTCON0(a6)		; straight copy
	move.l	#$ffffffff,BLTAFWM(a6)
	move.l	#0,BLTAMOD(a6)
	move.w	#$1194,BLTSIZE(a6)		; 70 lines x 20 words
	move.l	#PicCop,COP1LC(a6)		; show the big picture
	move.b	#4,IntroState
	rts
IntroToggle:					; every 2nd frame
	dc.w	$0000

IntroShine:
	eori.b	#1,IntroToggle
	beq.w	DoShine				; fade only every 2nd frame
	lea	PicCopCols,a0
	lea	PicPal,a1
	move.w	#31,d7				; 32 colours
.loop
	move.w	(a0),d0
	move.w	(a1)+,d1
	jsr	FadeColour
	move.w	d0,(a0)
	addq.w	#4,a0
	dbf	d7,.loop

*----------------------------------------------------------------------------
* Let a light run over the logo, 2 blits:
*   ShineBuf = shape of the light AND NOT stencil of the logo
*   picture  = light where ShineBuf is set, else the clean copy
*----------------------------------------------------------------------------
DoShine:
	btst.b	#14,DMACONR(a6)
	bne.w	DoShine
	addq.b	#1,ShineCnt
	andi.b	#3,ShineCnt			; every 4th frame..
	bne.s	.skip
	addq.w	#1,ShineX			; ..1 pixel to the right
.skip
ShineX	equ	*+2				; x position
	move.w	#30,d7
	ror.w	#4,d7				; low 4 bits is the shift
	move.w	d7,d0
	swap	d0
	andi.l	#$f0000000,d0
	move.l	d0,d5
	addi.l	#$fe20000,d0			; 2nd blit: D=AB OR (NOT B)C
	addi.l	#$d300000,d5			; 1st blit: D=A AND NOT B
	andi.l	#$fff,d7			; the rest is words..
	rol.w	#1,d7				; ..*2 = bytes
	move.l	#LogoCopy,d1			; clean copy
	move.l	#PicGfx+14400,d2		; the picture on the screen
	move.l	#LogoStencil,d3			; stencil
	add.l	d7,d3
	add.l	d7,d2
	add.l	d7,d1
	move.l	d5,BLTCON0(a6)
	move.l	#$ffffffff,BLTAFWM(a6)
	move.l	d3,BLTBPT(a6)
	move.l	#ShineMask,BLTAPT(a6)		; shape of the light
	move.l	#ShineBuf,BLTDPT(a6)
	move.w	#$22,BLTBMOD(a6)
	move.l	#0,BLTAMOD(a6)
	move.w	#$1183,BLTSIZE(a6)		; 70 rows x 3 words
.loop
	btst.b	#14,DMACONR(a6)
	bne.w	.loop
	move.l	d0,BLTCON0(a6)
	move.l	#$ffffffff,BLTAFWM(a6)
	move.l	#ShineGfx,BLTAPT(a6)		; colours of the light
	move.l	#ShineBuf,BLTBPT(a6)
	move.l	d1,BLTCPT(a6)
	move.l	d2,BLTDPT(a6)
	move.l	#$220000,BLTCMOD(a6)
	move.l	#$22,BLTAMOD(a6)
	move.w	#$1183,BLTSIZE(a6)		; 70 rows x 3 words
	rts

IntroPicOut:
	tst.b	FadeOutCnt			; finished? then fade the music
	beq.s	IntroMusicOut
	eori.b	#1,IntroToggle
	beq.w	DoShine
	subq.b	#1,FadeOutCnt			; 16 steps
	lea	PicCopCols,a0
	move.w	#31,d7
	clr.w	d1
.loop
	move.w	(a0),d0
	jsr	FadeColour
	move.w	d0,(a0)
	addq.w	#4,a0
	dbf	d7,.loop
	bra.w	DoShine

*----------------------------------------------------------------------------
* this rts can not be reached
*----------------------------------------------------------------------------
	dc.w	$4e75				; rts

IntroMusicOut:
	tst.w	mt_master
	beq.s	.skip
	subq.w	#1,mt_master			; mt_master down to 0
.skip
	rts

*----------------------------------------------------------------------------
* Load the pictures, start the intro and load the main program behind it.
*
* Here is a funny one: the read buffer is moved to the end of the pictures..
* but it was there allready! (it must have been somewhere else in an older
* version). And because the load above goes all the way to $1b884, the buffer
* is inside the last track of it. Track 9.1 is damaged by itself, but there is
* nothing we need on it, so nobody saw it.
*----------------------------------------------------------------------------
MainIntro:
	jsr	LoadNext			; cyl 4-9: the pictures
	move.l	#MFMBuf,ReadBuf
	move.l	#MFMBuf,DecodeBuf
	jsr	LoadNext			; cyl 10-34: the main program (takes a while..)
	jsr	MotorOff			; finally some peace
	move.w	#101,d7				; show the picture 2 more seconds
	clr.b	IntroFrame
.loop
	tst.b	IntroFrame
	beq.s	.loop
	clr.b	IntroFrame
	dbf	d7,.loop
	move.b	#5,IntroState			; fade out
.loop2
	tst.w	mt_master			; wait for silence
	bne.s	.loop2
	move.l	#$7fff7fff,INTENA(a6)		; interrupts all
	move.w	#$7ff,DMACON(a6)		; everything off
	jsr	mt_end
	move.l	MainPrg,a0			; the first long in the main program is its start
	jmp	(a0)

*----------------------------------------------------------------------------
* Move colour d0 one step towards colour d1, r g and b one by one.
*----------------------------------------------------------------------------
FadeColour:
	movem.l	d2-d3,-(sp)
	move.w	d0,d2
	move.w	d1,d3
	lsr.w	#8,d3
	lsr.w	#8,d2
	cmp.b	d3,d2				; red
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
