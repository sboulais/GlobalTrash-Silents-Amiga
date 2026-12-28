*----------------------------------------------------------------------
* endpart.s - THE END and loading of the last part
*----------------------------------------------------------------------

*----------------------------------------------------------------------------
* Script command $a. A waving road of squares, with THE END in front. We make
* the copper list now, every line has its own colours and its own address for
* bitplane 1. BandGfx has one line for every angle, so the whole thing is only
* done with the copper: "chunky" lines.
*----------------------------------------------------------------------------
EndPart:
	lea	EndCop,a0
	lea	TslCode+2386,a1			; tsl part is finished, use its memory
	move.w	#38,d7
.loop
	move.l	(a0)+,(a1)+
	dbf	d7,.loop
	move.w	#117,d0
	move.w	#157,d7				; 158 lines
	move.l	#$75e1fffe,d1			; right side of line $75
.loop2
	cmpi.w	#244,d0
	bpl.s	.skip
	cmpi.w	#148,d0				; line $94-$f3: THE END has 3 planes more
	bmi.s	.skip
	move.l	d1,(a1)+
	move.l	#$1005200,(a1)+			; 4 times, just to wait for the border
	move.l	#$1005200,(a1)+
	move.l	#$1005200,(a1)+
	move.l	#$1005200,(a1)+
	move.l	#$1860000,(a1)+			; colour 3
	move.l	#$1840000,(a1)+			; colour 2
	move.l	#$e28000,(a1)+			; low word of bitplane 1
	bra.s	.skip2
.skip
	move.l	d1,(a1)+
	move.l	#$1002200,(a1)+
	move.l	#$1002200,(a1)+
	move.l	#$1002200,(a1)+
	move.l	#$1002200,(a1)+
	move.l	#$1860000,(a1)+
	move.l	#$1840000,(a1)+
	move.l	#$e28000,(a1)+
.skip2
	addi.l	#$1000000,d1
	addq.w	#1,d0				; next line
	dbf	d7,.loop2
	move.l	#$1000200,(a1)+
	move.l	#$880000,(a1)+
	lea	Script,a0			; from here on we destroy the code we don't need anymore!
	move.w	#$6c9,d7			; plane 2: all bits set
.loop3
	move.l	#-1,(a0)+
	dbf	d7,.loop3
	lea	EndPlane3,a0			; planes 3-5: clear
	move.w	#$145d,d7
.loop4
	clr.l	(a0)+
	dbf	d7,.loop4
.wblit
	btst.b	#14,DMACONR(a6)
	bne.s	.wblit
	move.l	#$9f00000,BLTCON0(a6)		; channels AD, D=A
	move.l	#$ffffffff,BLTAFWM(a6)
	move.l	#TheEndGfx,BLTAPT(a6)
	move.l	#EndPlane3+16,BLTDPT(a6)	; and THE END in the middle of them
	move.l	#$20,BLTAMOD(a6)
	move.w	#$4806,BLTSIZE(a6)		; 288 lines x 6 words
	move.l	#EndIrq,IrqJump			; start
	move.l	#TslCode+2386,COP2LC(a6)
	bsr.w	LoadNext			; load it while the road is moving (21 cylinders)
	move.l	#EndOutIrq,EndIrqJump		; and then out
.loop5
	tst.w	EndReady			; ready?
	beq.w	.loop5
	move.w	#$7fff,INTREQ(a6)		; clear requests all
	move.w	#$7fff,INTENA(a6)		; interrupts all
	move.w	#$7ff,DMACON(a6)		; disable AUD0+AUD1+AUD2+AUD3+DISK+SPRITE+BLITTER+COPPER+BITPLANE+MASTER+BLITHOG
	jmp	LastPart			; se dig ikke tilbage

EndIrq:
	bsr.w	EndTextFade
	bsr.w	RoadClear
	bsr.w	RoadDraw
	bsr.w	RoadSquares
	bsr.w	RoadCalc
	bsr.w	RoadNext
EndIrqJump	equ	*+2			; patched by the program
	jsr	DoNothing
	rts

*----------------------------------------------------------------------------
* Loading is done: fade the music and stop the road
*----------------------------------------------------------------------------
EndOutIrq:
	tst.w	EndMusCnt
	bne.w	EndMusicOut
	move.b	#1,EndTextOut			; fade THE END
	move.w	#24,RoadCnt			; keep the road black
	tst.b	EndTextCnt
	bne.s	.skip
	move.l	#EndPanelIrq,IrqJump		; panel is next
	move.l	#EmptyCop,COP2LC(a6)
.skip
	rts
EndMusCnt:
	dc.w	$0028
EndPanCnt:
	dc.w	$0010
EndReady:
	dc.w	$0000

EndPanelIrq:
	bsr.w	PanelOut
	subi.w	#1,EndPanCnt
	bne.s	.skip
	move.w	#1,EndReady
	addi.b	#1,EndPanCnt			; no underflow please
.skip
	rts

EndMusicOut:
	subq.w	#1,EndMusCnt
	tst.w	np_master
	beq.w	.skip
	subi.w	#2,np_master			; 2 steps each frame
	bne.w	.skip
	move.w	#0,AUD0VOL(a6)			; silence..
	move.w	#0,AUD1VOL(a6)
	move.w	#0,AUD2VOL(a6)
	move.w	#0,AUD3VOL(a6)
	move.l	#ExcRTE,FirstVec+54.w		; BUG: this writes to $4e! $6c was meant, but it does no harm
.skip
	rts
	dc.b	$00
EndTextOut:
	dc.b	$00
EndTextCnt:
	dc.w	$0f79
RoadCnt:					; frames to next road shape
	dc.w	$0028

*----------------------------------------------------------------------------
* Every 300 frames: fade the road out, take a new shape and colours, fade in.
*----------------------------------------------------------------------------
RoadNext:
	cmpi.w	#200,RoadCnt			; hold here until..
	beq.w	.skip
	subq.w	#1,RoadCnt
.skip
	move.w	RoadCnt,d0
	bne.s	.skip2
	move.w	#300,RoadCnt			; again
.loop
	rts
.skip2
	cmpi.w	#32,d0
	bpl.s	.loop
	cmpi.w	#17,d0
	bpl.s	RoadOut
	cmpi.w	#16,d0				; the change is in the dark
	bmi.s	RoadIn

RoadChange:
	move.l	RoadShapePtr,a0
	move.w	(a0)+,d0
	cmpi.w	#$8000,d0
	bne.s	.skip
	lea	RoadShapes,a0
	move.w	(a0)+,d0
.skip
	move.w	d0,RoadStep1			; the sine steps are written into the code
	move.w	(a0)+,RoadAdd1
	move.w	(a0)+,RoadSin1
	move.w	(a0)+,RoadStep2
	move.w	(a0)+,RoadAdd2
	move.w	(a0)+,RoadSin2
	move.w	(a0)+,RoadSpeed
	move.l	a0,RoadShapePtr
	addq.w	#4,RoadPalPtr+2			; low word only
	move.l	RoadPalPtr,a0
	move.l	(a0),d0
	bne.s	.skip2
	move.l	#RoadPalList,RoadPalPtr
.skip2
	rts

RoadOut:
	lea	RoadCols,a0
	move.w	#31,d7
	clr.w	d1
.loop
	move.w	(a0),d0
	bsr.w	FadeColour
	move.w	d0,(a0)+
	dbf	d7,.loop
	rts

RoadIn:
	move.l	RoadPalPtr,a1
	move.l	(a1),a1
	lea	RoadCols,a0
	move.w	#31,d7
.loop
	move.w	(a0),d0
	move.w	(a1)+,d1
	bsr.w	FadeColour
	move.w	d0,(a0)+
	dbf	d7,.loop
	rts
RoadShapePtr:
	dc.l	RoadShapes
RoadShapes:					; step1,add1,start1,step2,add2,start2,speed
	dc.w	0,-32,4096,0,-32,4096,20
	dc.w	$8000				; end
RoadPalPtr:
	dc.l	RoadPalPtr
RoadPalList:
	dc.l	RoadPal2
	dc.l	RoadPal3
	dc.l	RoadPal1
	dc.l	0
RoadPal1:					; light and dark, 8 angles * 2
	dc.w	$0888,$0222,$0666,$0111,$0999,$0333,$0777,$0111
	dc.w	$0aaa,$0333,$0777,$0222,$0bbb,$0444,$0888,$0333
	dc.w	$0ccc,$0444,$0999,$0333,$0ddd,$0555,$0999,$0444
	dc.w	$0eee,$0555,$0aaa,$0444,$0fff,$0666,$0aaa,$0555
RoadPal2:
	dc.w	$0008,$0002,$0006,$0001,$0009,$0003,$0007,$0001
	dc.w	$000a,$0003,$0007,$0002,$000b,$0004,$0008,$0003
	dc.w	$000c,$0004,$0009,$0003,$000d,$0005,$0009,$0004
	dc.w	$000e,$0005,$000a,$0004,$000f,$0006,$000a,$0005
RoadPal3:
	dc.w	$0088,$0022,$0066,$0011,$0099,$0033,$0077,$0011
	dc.w	$00aa,$0033,$0077,$0022,$00bb,$0044,$0088,$0033
	dc.w	$00cc,$0044,$0099,$0033,$00dd,$0055,$0099,$0044
	dc.w	$00ee,$0055,$00aa,$0044,$00ff,$0066,$00aa,$0055
RoadZoom:
	dc.w	$0004

*----------------------------------------------------------------------------
* y position of 129 lines: sum of 2 sines divided by the distance.
*----------------------------------------------------------------------------
RoadCalc:
	lea	RoadY,a0			; results
	lea	Cosine,a1
RoadStep1	equ	*+2			; patched by the program
	addi.w	#0,RoadSin1
RoadStep2	equ	*+2			; patched by the program
	addi.w	#0,RoadSin2
	move.w	RoadSin1,d0
	move.w	RoadSin2,d2
	move.w	#128,d7
	move.w	RoadZoom,d4			; perspective
	move.w	d4,d5
	lsl.w	#7,d4
	addi.w	#220,d4
.loop
RoadAdd1	equ	*+2			; patched by the program
	addi.w	#0,d0
	andi.w	#$1ffe,d0
RoadAdd2	equ	*+2			; patched by the program
	addi.w	#0,d2
	andi.w	#$1ffe,d2
	move.w	0(a1,d0.w),d1
	asr.w	#1,d1
	move.w	0(a1,d2.w),d3
	asr.w	#1,d3
	add.w	d3,d1
	ext.l	d1
	asl.l	#Vec_Reset,d1			; *256/distance
	divs.w	d4,d1
	asr.w	#3,d1
	addi.w	#$a00,d1			; bits 5-12 = line number*32, ready for the copper list
	move.w	d1,(a0)+
	sub.w	d5,d4				; coming closer
	dbf	d7,.loop
	rts

*----------------------------------------------------------------------------
* Which lines have a light square and which have a dark one
*----------------------------------------------------------------------------
RoadSquares:
RoadSpeed	equ	*+2			; patched by the program
	subi.b	#0,RoadPos
	move.b	RoadPos,d0
	move.w	#127,d7
	lea	RoadLight,a0
.loop
	addi.b	#5,d0				; change every 128/5 lines
	bpl.s	.skip
	move.b	#1,(a0)+
	dbf	d7,.loop
	rts
.skip
	clr.b	(a0)+
	dbf	d7,.loop
	rts
RoadPos:
	dc.w	$0003

EndTextIn:
	lea	TslCode+2432,a0
	lea	TheEndCols,a1
	move.w	#6,d7
.loop
	move.w	(a0),d0
	move.w	(a1)+,d1
	bsr.w	FadeColour
	move.w	d0,(a0)
	move.w	d0,4(a0)
	addq.w	#8,a0
	dbf	d7,.loop
	rts

EndTextFade:
	move.b	EndTextOut,d0
	beq.s	EndTextIn			; still loading
	subq.b	#1,EndTextCnt
	lea	TslCode+2432,a0
	move.w	#6,d7
	clr.w	d1
.loop
	move.w	(a0),d0
	bsr.w	FadeColour
	move.w	d0,(a0)
	move.w	d0,4(a0)
	addq.w	#8,a0
	dbf	d7,.loop
	rts

RoadClear:
	lea	TslCode+2564,a0
	move.w	#157,d7
.loop
	clr.w	(a0)
	clr.w	4(a0)
	add.w	#32,a0				; 32 bytes for each line in the copper list
	dbf	d7,.loop
	rts

*----------------------------------------------------------------------------
* Draw the road: from the horizon to the front. Each line of the graphics is
* repeated from its own y to the y of the next one, so the near ones hide the
* ones behind them - hidden surface for free.
*----------------------------------------------------------------------------
RoadDraw:
	clr.w	d3
	lea	RoadCols,a4
	lea	TslCode+2564,a0
	lea	RoadY,a1
	lea	RoadLight,a3
	move.w	#BandGfx&$ffff,d4		; low word of BandGfx
	move.w	#127,d7				; 128 lines
	move.w	(a1)+,d0

RoadLine:
	move.w	(a1)+,d1
	sub.w	d1,d0				; height of this line
	bpl.s	RoadDown
	neg.w	d0				; going up
	move.l	a0,a2
	move.w	d1,d2				; y*32
	andi.b	#$e0,d2
	add.w	d2,a2
	move.w	d0,d5				; colour from the angle, mean value of 2 lines
	add.w	d3,d5
	move.w	d0,d3
	lsr.w	#2,d5
	andi.w	#$f8,d5
	movem.w	0(a4,d5.w),d5-d6
	lsr.w	#5,d0				; number of rasterlines
	tst.b	(a3)+				; light or dark
	beq.s	RoadUpDark
	tst.w	d7
	beq.s	.skip
.loop
	move.w	d4,8(a2)			; bitplane address
	move.w	d6,(a2)				; colour 3
	move.w	d5,4(a2)			; colour 2
.skip
	sub.w	#32,a2
	dbf	d0,.loop
	move.w	d1,d0
	addi.w	#44,d4
	dbf	d7,RoadLine
	rts

RoadUpDark:
	tst.w	d7
	beq.s	.skip
.loop
	move.w	d4,8(a2)
	move.w	d5,(a2)
	move.w	d6,4(a2)
.skip
	sub.w	#32,a2
	dbf	d0,.loop
	move.w	d1,d0
	addi.w	#44,d4
	dbf	d7,RoadLine
	rts

RoadDown:
	move.l	a0,a2
	move.w	d1,d2
	andi.b	#$e0,d2
	add.w	d2,a2
	move.w	d0,d5
	add.w	d3,d5
	move.w	d0,d3
	lsr.w	#2,d5
	andi.w	#$f8,d5
	movem.w	4(a4,d5.w),d5-d6
	lsr.w	#5,d0
	add.w	#32,a2
	tst.b	(a3)+
	beq.s	RoadDownDark
	tst.w	d7
	beq.s	.skip
.loop
	move.w	d4,8(a2)
	move.w	d6,(a2)
	move.w	d5,4(a2)
.skip
	add.w	#32,a2
	dbf	d0,.loop
	move.w	d1,d0
	addi.w	#44,d4
	dbf	d7,RoadLine
	rts

RoadDownDark:
	tst.w	d7
	beq.s	.skip
.loop
	move.w	d4,8(a2)
	move.w	d5,(a2)
	move.w	d6,4(a2)
.skip
	add.w	#32,a2
	dbf	d0,.loop
	move.w	d1,d0
	addi.w	#44,d4
	dbf	d7,RoadLine
	rts
RoadSin1:
	dc.w	$1000
RoadSin2:
	dc.w	$1000
TheEndCols:					; = TheEndPal
	dc.w	$0eef,$0bbc,$0889,$0667,$0445,$0558,$066a
RoadY:
	ds.w	129
RoadLight:
	ds.w	64
RoadCols:
	ds.w	32
EndCop:
	dc.w	$7407,$fffe			; wait line 116
	dc.w	COLOR00,$0000
	dc.w	BPLCON0,$0200			; 0 bitplanes
	dc.w	DIWSTRT,$7571
	dc.w	DIWSTOP,$2cd1
	dc.w	DDFSTRT,$0030
	dc.w	DDFSTOP,$00d8
	dc.w	BPLCON1,$0000
	dc.w	BPLCON2,$0000
	dc.w	BPL1MOD,$0000
	dc.w	BPL2MOD,$0000
	dc.w	COLOR06,$0000
	dc.w	COLOR07,$0000
	dc.w	COLOR10,$0000
	dc.w	COLOR11,$0000
	dc.w	COLOR14,$0000
	dc.w	COLOR15,$0000
	dc.w	COLOR18,$0000
	dc.w	COLOR19,$0000
	dc.w	COLOR22,$0000
	dc.w	COLOR23,$0000
	dc.w	COLOR26,$0000
	dc.w	COLOR27,$0000
	dc.w	COLOR30,$0000
	dc.w	COLOR31,$0000
	dc.w	BPL1PTH,BandGfx>>16,BPL1PTL,BandGfx&$ffff
	dc.w	BPL2PTH,Script>>16,BPL2PTL,Script&$ffff
	dc.w	BPL3PTH,EndPlane3>>16,BPL3PTL,EndPlane3&$ffff
	dc.w	BPL4PTH,EndPlane4>>16,BPL4PTL,EndPlane4&$ffff
	dc.w	BPL5PTH,EndPlane5>>16,BPL5PTL,EndPlane5&$ffff
	dc.w	COLOR01,$0000
	dc.w	COLOR02,$0000
	dc.w	COLOR03,$0000
	dc.w	BPLCON0,$2200			; 2 bitplanes
