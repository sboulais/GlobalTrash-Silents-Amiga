*----------------------------------------------------------------------
* bobs.s - vector bobs and text
*----------------------------------------------------------------------

*----------------------------------------------------------------------------
* 57 bobs in a starfield. No sort is needed: the bobs have a fixed distance in z
* (BobPoints has 64 of them with 4 between), we only
* start at another one in the list. So the biggest is always the last.
*----------------------------------------------------------------------------
BobSizes:					; bltsize for each one, near = bigger
	dc.w	$06c2,$06c2,$06c2,$06c2,$06c2,$06c2,$06c2,$06c2
	dc.w	$06c2,$06c2,$06c2,$06c2,$06c2,$06c2,$06c2,$0782
	dc.w	$0782,$0782,$0782,$0782,$0782,$0782,$0782,$0782
	dc.w	$0782,$0782,$0782,$0782,$0842,$0842,$0842,$0842
	dc.w	$0842,$0842,$0842,$0842,$0842,$0902,$0902,$0902
	dc.w	$0902,$0902,$0902,$0902,$0902,$09c2,$09c2,$09c2
	dc.w	$09c2,$09c2,$09c2,$0a82,$0a82,$0a82,$0a82,$0b42
	dc.w	$0b42,$0b42,$0b42,$0b42,$0b42,$0b42,$0b42

Bobs:
	bsr.w	InitSprites
	move.b	#48,BobsCnt1			; frames before the text
	move.b	#48,BobsCnt2			; frames after
	move.b	#1,BobsFade1
	move.b	#1,BobsFade2
	lea	BobScr1,a0
.loop
	clr.w	(a0)+
	cmp.l	#EndMem,a0
	bne.s	.loop
	move.l	TextPalPtr,a1			; next palette for the text
	addq.l	#2,TextPalPtr
	lea	TextPals,a0
	add.w	(a1),a0
	lea	BobTxtCols,a1
	move.w	#6,d7
.loop2
	move.w	(a0)+,(a1)
	addq.w	#4,a1
	dbf	d7,.loop2
	move.l	#BobCop,COP2LC(a6)		; dual playfield: 3 planes text, 3 planes bobs
	bsr.w	RandomBobs			; random positions
	clr.b	VBFlag

BobsIn:
	tst.b	VBFlag
	beq.s	BobsIn
	bsr.w	DrawBobs
	subi.b	#1,BobsFade1
	bne.s	.skip
	move.b	#2,BobsFade1
	move.w	#6,d7
	lea	BobCols,a0			; bobs
	lea	BobPal,a1
.loop
	move.w	(a1)+,d1
	move.w	(a0),d0
	bsr.w	FadeColour
	move.w	d0,(a0)
	addq.w	#4,a0
	dbf	d7,.loop
.skip
	clr.b	VBFlag
	subq.b	#1,BobsCnt1
	bne.s	BobsIn
	move.l	#TextIrq,IrqJump		; now start the text writer

BobsText:
	tst.b	VBFlag
	beq.s	BobsText
	bsr.w	DrawBobs
	clr.b	VBFlag
	cmpi.b	#2,TextState			; page finished?
	bne.s	BobsText

BobsOut:
	tst.b	VBFlag
	beq.s	BobsOut
	bsr.w	DrawBobs
	subi.b	#1,BobsFade2
	bne.s	.skip
	move.b	#2,BobsFade2
	move.w	#6,d7
	lea	BobCols,a0
	clr.w	d1
.loop
	move.w	(a0),d0
	bsr.w	FadeColour
	move.w	d0,(a0)
	addq.w	#4,a0
	dbf	d7,.loop
.skip
	clr.b	VBFlag
	subq.b	#1,BobsCnt2
	bne.s	BobsOut
	move.w	#15,d7				; and the text
	clr.b	VBFlag
.loop2
	tst.b	VBFlag
	beq.s	.loop2
	move.w	#6,d6
	lea	BobTxtCols,a0
	clr.w	d1
.loop3
	move.w	(a0),d0
	bsr.w	FadeColour
	move.w	d0,(a0)
	addq.w	#4,a0
	dbf	d6,.loop3
	clr.b	VBFlag
	dbf	d7,.loop2
	move.l	#EmptyCop,COP2LC(a6)
	rts
BobsCnt1:
	dc.b	$30
BobsCnt2:
	dc.b	$30
BobsFade1:
	dc.b	$01
BobsFade2:
	dc.b	$01

*----------------------------------------------------------------------------
* Bplcon2 is changed on the way down: the sprites and the text are in front of
* the bobs, but not in the first lines and not below the screen.
*----------------------------------------------------------------------------
BobCop:
	dc.w	$7407,$fffe			; wait line 116
	dc.w	COLOR00,$0000
	dc.w	BPLCON0,$0200			; 0 bitplanes
	dc.w	DIWSTRT,$7581
	dc.w	DIWSTOP,$2cc1
	dc.w	DDFSTRT,$0038
	dc.w	DDFSTOP,$00d0
	dc.w	BPLCON1,$0000
	dc.w	BPLCON2,$0064
	dc.w	BPL1MOD,$0050
	dc.w	BPL2MOD,$0056
	dc.w	BPL1PTH,$0007
	dc.w	BPL1PTL,$b8b8
	dc.w	BPL3PTH,$0007
	dc.w	BPL3PTL,$b8e0
	dc.w	BPL5PTH,$0007
	dc.w	BPL5PTL,$b908
	dc.w	COLOR01,$0000
	dc.w	COLOR02,$0000
	dc.w	COLOR03,$0000
	dc.w	COLOR04,$0000
	dc.w	COLOR05,$0000
	dc.w	COLOR06,$0000
	dc.w	COLOR07,$0000
	dc.w	BPL2PTH,$0007
	dc.w	BPL4PTH,$0007
	dc.w	BPL6PTH,$0007
	dc.w	BPL2PTL
BobPl2Lo:
	dc.w	$1c00
	dc.w	BPL4PTL
BobPl4Lo:
	dc.w	$1c2a
	dc.w	BPL6PTL
BobPl6Lo:
	dc.w	$1c54
	dc.w	COLOR09
BobCols:
	dc.w	$0000
	dc.w	COLOR10,$0000
	dc.w	COLOR11,$0000
	dc.w	COLOR12,$0000
	dc.w	COLOR13,$0000
	dc.w	COLOR14,$0000
	dc.w	COLOR15,$0000
	dc.w	COLOR17,$0000
	dc.w	COLOR18,$0000
	dc.w	COLOR19,$0000
	dc.w	COLOR21,$0000
	dc.w	COLOR22,$0000
	dc.w	COLOR23,$0000
	dc.w	COLOR25,$0000
	dc.w	COLOR26,$0000
	dc.w	COLOR27,$0000
	dc.w	COLOR29,$0000
	dc.w	COLOR30,$0000
	dc.w	COLOR31,$0000
	dc.w	$7501,$fffe			; wait line 117
	dc.w	BPLCON0,$6600			; 6 bitplanes, dual playfield
	dc.w	$7c01,$fffe			; wait line 124
	dc.w	BPLCON2,$0024
	dc.w	COLOR01
BobTxtCols:
	dc.w	$0000
	dc.w	COLOR02,$0000
	dc.w	COLOR03,$0000
	dc.w	COLOR04,$0000
	dc.w	COLOR05,$0000
	dc.w	COLOR06,$0000
	dc.w	COLOR07,$0000
	dc.w	$ffe1,$fffe			; wait line 255
	dc.w	$0ce1,$fffe			; wait line 12
	dc.w	BPLCON2,$0064
	dc.w	COLOR01,$0000
	dc.w	COLOR02,$0000
	dc.w	COLOR03,$0000
	dc.w	COLOR04,$0000
	dc.w	COLOR05,$0000
	dc.w	COLOR06,$0000
	dc.w	COLOR07,$0000
	dc.w	COPJMP1,$0000
BobSpeedX:
	dc.w	$0800
BobSpeedY:
	dc.w	$0800
BobSpeedZ:
	dc.w	$1000
BobWait:					; straight ahead for 400 frames
	dc.w	$0190

DrawBobs:
	tst.w	BobWait
	beq.s	.skip
	subq.w	#1,BobWait
	bra.s	BobSwap
.skip
	addi.w	#24,BobSpeedX			; speed is 3 cosines
	addi.w	#-18,BobSpeedY
	addi.w	#10,BobSpeedZ
	andi.w	#$1ffe,BobSpeedX
	andi.w	#$1ffe,BobSpeedY
	andi.w	#$1ffe,BobSpeedZ

BobSwap:
	move.w	BobScreen+2,d0			; swap screens
	move.w	BobClrScr+2,BobScreen+2
	move.w	d0,BobClrScr+2
	move.w	d0,BobPl2Lo
	addi.w	#42,d0
	move.w	d0,BobPl4Lo
	addi.w	#42,d0
	move.w	d0,BobPl6Lo
	lea	Cosine,a0			; add speed to the position
	movem.w	BobSpeedX,d0-d2
	move.w	0(a0,d0.w),d0
	ext.l	d0
	add.l	d0,BobPosX
	move.w	0(a0,d1.w),d0
	ext.l	d0
	add.l	d0,BobPosY
	move.w	0(a0,d2.w),d0
	ext.l	d0
	add.l	d0,BobPosZ
BobPosX	equ	*+2				; patched by the program
	move.l	#0,d0
	asr.l	#4,d0
	andi.b	#$fe,d0				; must be even
	move.w	d0,BobAddX
BobPosY	equ	*+2				; patched by the program
	move.l	#0,d0
	asr.l	#4,d0
	andi.b	#$fe,d0
	move.w	d0,BobAddY
BobPosZ	equ	*+2				; patched by the program
	move.l	#0,d0
	asr.l	#Vec_Reset,d0
	asr.l	#3,d0
	andi.b	#$fe,d0
	move.w	d0,BobAddZ
	move.l	BobScreen,a0			; screen start - offset
	sub.w	#$764,a0
	lea	BobGfxOffs,a1			; graphics for the size
	lea	BobPoints,a2
	move.w	BobAddZ,d0
	andi.w	#$fc,d0				; 4 bytes*64 -> find the one that is far away
	move.w	d0,d1
	lsr.w	#1,d1				; *6 bytes
	add.w	d1,d0
	add.w	d0,a2
	lea	BobGfx,a3
	lea	BobMask,a4
	lea	BobSizes,a5
	move.w	#56,d7				; 57 bobs
	move.w	#$8400,DMACON(a6)		; blitter nasty
	move.w	#$400,DMACON(a6)		; disable BLITHOG
.wblit
	btst.b	#14,DMACONR(a6)
	bne.s	.wblit
	move.l	#$ffff0000,BLTAFWM(a6)		; last word mask = 0: source is 1 word, bob is 2
	move.l	#$a0026,BLTAMOD(a6)
	move.l	#$26000a,BLTCMOD(a6)

BobLoop:
	movem.w	(a2)+,d0-d1/d4
BobAddX	equ	*+2				; patched by the program
	addi.w	#0,d0
BobAddY	equ	*+2				; patched by the program
	addi.w	#0,d1
BobAddZ	equ	*+2				; patched by the program
	addi.w	#0,d4
	andi.w	#$ff,d4				; z wraps
	andi.w	#$7fff,d1			; y wraps
	subi.w	#$4000,d1
	ext.l	d0
	ext.l	d1
	asl.l	#5,d0				; perspective
	asl.l	#5,d1
	asl.w	#5,d4
	addi.w	#$e00,d4
	divs.w	d4,d0
	divs.w	d4,d1
	addi.w	#88,d1				; clip
	bmi.w	BobSkip
	cmpi.w	#175,d1
	bpl.w	BobSkip
	addi.w	#168,d0				; clip
	bmi.w	BobSkip
	cmpi.w	#$14f,d0
	bpl.w	BobSkip
	move.l	a0,d2
	move.b	d0,d3
	move.w	d1,d5
	asl.w	#1,d5				; y*126: 3 planes of 42 bytes
	asl.w	#7,d1
	sub.w	d5,d1
	ext.l	d1
	lsr.w	#3,d0
	add.w	d0,d1
	add.l	d1,d2
	move.l	#$fca0,d0			; bltcon0: cookie cut
	andi.w	#$f,d3
	or.b	d3,d0
	swap	d0
	move.b	d3,d0
	ror.l	#4,d0				; shift for a and b
	move.l	a3,d5
	move.l	a4,d6
	add.l	(a1),d5				; gfx and mask
	add.l	(a1)+,d6
	move.w	#$8400,DMACON(a6)		; enable BLITHOG
	move.w	#$400,DMACON(a6)		; disable BLITHOG
	move.l	d0,BLTCON0(a6)
	move.l	d5,BLTBPT(a6)
	move.l	d6,BLTAPT(a6)
	move.l	d2,BLTCPT(a6)
	move.l	d2,BLTDPT(a6)
	move.w	(a5)+,BLTSIZE(a6)		; go
	dbf	d7,BobLoop

BobClear:
	move.w	#$8400,DMACON(a6)		; enable BLITHOG
	move.w	#$400,DMACON(a6)		; disable BLITHOG
	move.l	#$1000000,BLTCON0(a6)		; clear the other screen while we do something else
	move.l	BobClrScr,BLTDPT(a6)
	move.w	#2,BLTDMOD(a6)
	move.w	#$7814,BLTSIZE(a6)		; 480 lines x 20 words
	rts

BobSkip:
	addq.w	#4,a1
	dbf	d7,BobLoop
	bra.s	BobClear
	dc.l	MusicMod
BobGfxOffs:
	dc.l	$0000000c
	dc.l	$0000000c
	dc.l	$0000000c
	dc.l	$0000000c
	dc.l	$0000000c
	dc.l	$0000000c
	dc.l	$0000000c
	dc.l	$0000000c
	dc.l	$0000000c
	dc.l	$0000000c
	dc.l	$0000000c
	dc.l	$0000000c
	dc.l	$0000000c
	dc.l	$0000000c
	dc.l	$0000000c
	dc.l	$0000000a
	dc.l	$0000000a
	dc.l	$0000000a
	dc.l	$0000000a
	dc.l	$0000000a
	dc.l	$0000000a
	dc.l	$0000000a
	dc.l	$0000000a
	dc.l	$0000000a
	dc.l	$0000000a
	dc.l	$0000000a
	dc.l	$0000000a
	dc.l	$0000000a
	dc.l	$00000008
	dc.l	$00000008
	dc.l	$00000008
	dc.l	$00000008
	dc.l	$00000008
	dc.l	$00000008
	dc.l	$00000008
	dc.l	$00000008
	dc.l	$00000008
	dc.l	$00000006
	dc.l	$00000006
	dc.l	$00000006
	dc.l	$00000006
	dc.l	$00000006
	dc.l	$00000006
	dc.l	$00000006
	dc.l	$00000006
	dc.l	$00000004
	dc.l	$00000004
	dc.l	$00000004
	dc.l	$00000004
	dc.l	$00000004
	dc.l	$00000004
	dc.l	$00000002
	dc.l	$00000002
	dc.l	$00000002
	dc.l	$00000002
	dc.l	$00000000
	dc.l	$00000000
	dc.l	$00000000
	dc.l	$00000000
	dc.l	$00000000
	dc.l	$00000000

*----------------------------------------------------------------------------
* The cheapest random generator in Denmark: 5 instructions that write the
* result into each other's operands, and round again.
*----------------------------------------------------------------------------
RandomBobs:
	lea	BobPoints,a0			; 64 bobs, the list is there twice: no wrap test in the loop
	lea	BobPoints2,a1			; 2nd copy
	move.w	#63,d7
	move.w	#-4,d1
.loop
	addi.w	#$373f,Rnd1a
Rnd1a	equ	*+2				; patched by the program
	eori.w	#$ffa1,Rnd1b
Rnd1b	equ	*+2				; patched by the program
	subi.w	#$1929,Rnd1c
Rnd1c	equ	*+2				; patched by the program
	addi.w	#$bb16,Rnd1d
Rnd1d	equ	*+2				; patched by the program
	eori.w	#$1b49,Rnd1e
Rnd1e	equ	*+2				; patched by the program
	move.w	#$8c8e,d0
	move.w	d0,(a0)+			; x
	move.w	d0,(a1)+
	addi.w	#$53c3,Rnd2a
Rnd2a	equ	*+2				; patched by the program
	eori.w	#$ff8a,Rnd2b
Rnd2b	equ	*+2				; patched by the program
	subi.w	#$fd0d,Rnd2c
Rnd2c	equ	*+2				; patched by the program
	addi.w	#$aefa,Rnd2d
Rnd2d	equ	*+2				; patched by the program
	eori.w	#$3685,Rnd2e
Rnd2e	equ	*+2				; patched by the program
	move.w	#$f98,d0
	move.w	d0,(a0)+			; y
	move.w	d0,(a1)+
	move.w	d1,(a0)+			; z
	move.w	d1,(a1)+
	subq.w	#4,d1
	dbf	d7,.loop
	rts
	dc.l	0
BobClrScr:
	dc.l	BobScr1
BobScreen:
	dc.l	BobScr2
