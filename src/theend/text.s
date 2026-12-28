*----------------------------------------------------------------------
* text.s - the text
*----------------------------------------------------------------------

*----------------------------------------------------------------------------
* 20 lines, 8x8 letters. The first byte is the x position.
*----------------------------------------------------------------------------
WritePage:
	lea	TextScr,a0			; clear
	move.w	#$13ff,d7
.loop
	clr.l	(a0)+
	dbf	d7,.loop
	lea	TextScr2,a0
	move.l	TextPtr,a1
	lea	CredFont-1,a2
	lea	CharTab,a4
	move.w	#19,d7				; 20 lines
.loop2
	move.l	a0,a3
	add.w	#640,a0
	clr.w	d0
	move.b	(a1)+,d0			; x
	add.w	d0,a3
.loop3
	clr.w	d0
	move.b	(a1)+,d0
	beq.s	.skip2
	move.b	0(a4,d0.w),d0			; which letter? 0 = space
	beq.s	.skip
	move.w	#15,d6				; 8 lines, 2 planes
	move.l	a3,a5
.loop4
	move.b	0(a2,d0.w),(a5)
	addi.w	#40,d0
	add.w	#40,a5
	dbf	d6,.loop4
.skip
	addq.w	#1,a3
	bra.s	.loop3
.skip2
	dbf	d7,.loop2
	move.l	a1,TextPtr
	rts
TextPtr:
	dc.l	CredText
CredText:
	dc.b	$07,"the complete credits list",$00
	dc.b	$09,"in order of apperance",$00
	dc.b	$00,$00
	dc.b	$00,$00
	dc.b	$11,"coding",$00
	dc.b	$10,"sunjohn",$00
	dc.b	$10,"graphics",$00
	dc.b	$0e,"mikael balle",$00
	dc.b	$11,"music",$00
	dc.b	$0f,"jesper kyd",$00
	dc.b	$05,"full-screen global trash logo",$00
	dc.b	$11,"sionic",$00
	dc.b	$00,$00
	dc.b	$10,"directed",$00
	dc.b	$10,"produced",$00
	dc.b	$10,"designed",$00
	dc.b	$0c,"and developed by",$00
	dc.b	$09,"kyd-balle productions",$00
	dc.b	$00,$00
	dc.b	$00,$00
CredText2:
	dc.b	$00,$00
	dc.b	$00,$00
	dc.b	$00,$00
	dc.b	$00,$00
	dc.b	$0a,"special regards to :",$00
	dc.b	$00,$00
	dc.b	$0b,"conqueror and zike",$00
	dc.b	$10,"crionics",$00
	dc.b	$0c,"flash production",$00
	dc.b	$0d,"lasses venner",$00
	dc.b	$0f,"moses team",$00
	dc.b	$11,"rebels",$00
	dc.b	$0b,"red sector-tristar",$00
	dc.b	$0f,"swampions",$00
	dc.b	$00,$00
	dc.b	$03,"sorry for all we have not included,",$00
	dc.b	$03,"but this is only a one disk demo.",$00
	dc.b	$00,$00
	dc.b	$00,$00
	dc.b	$00,$00
CredText3:
	dc.b	$04,"consider to support these boards",$00
	dc.b	$00,$00
	dc.b	$01,"terminal disaster whq 215 739 2150",$00
	dc.b	$00,$00
	dc.b	$01,"crime zone   euro hq  -46 87 178 910",$00
	dc.b	$00,$00
	dc.b	$01,"next generation       514 272 8946",$00
	dc.b	$00,$00
	dc.b	$01,"moldavia              -32 13 55 29 03",$00
	dc.b	$00,$00
	dc.b	$01,"ultimate dream        -44 234 35 32 50",$00
	dc.b	$00,$00
	dc.b	$07,"or write to this address :",$00
	dc.b	$0e,"the silents",$00
	dc.b	$0d,"poste restante",$00
	dc.b	$0e,"5800 nyborg",$00
	dc.b	$0f,"denmark",$00
	dc.b	$00,$00
	dc.b	$00,$00
	dc.b	$02,"hold down right button to pause text",$00

*----------------------------------------------------------------------------
* which palette for the 20 lines on each page
*----------------------------------------------------------------------------
TextCols:
	dc.b	$00,$00,$00,$00,$07,$01,$07,$02,$07,$03,$07,$05,$00,$07,$07,$07,$07,$06,$00,$00
	dc.b	$00,$00,$00,$00,$00,$00,$01,$02,$03,$04,$05,$06,$01,$02,$00,$00,$00,$00,$00,$00
	dc.b	$00,$00,$01,$00,$02,$00,$03,$00,$04,$00,$05,$00,$00,$01,$02,$03,$04,$00,$00,$00
PagesLeft:
	dc.w	$0003

*----------------------------------------------------------------------------
* 8 palettes, 3 colours
*----------------------------------------------------------------------------
TextPals:
	dc.w	$0eee,$0bbb,$0777
	dc.w	$0adf,$058a,$0268
	dc.w	$09fa,$05b8,$0364
	dc.w	$0efd,$09a7,$0674
	dc.w	$0faf,$0d6d,$0939
	dc.w	$0fdd,$0c9a,$0a67
	dc.w	$0fe8,$0ba4,$0860
	dc.w	$0bbb,$0999,$0555
CharTab:					; ascii to letter
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	dc.b	$00,$25,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$28,$26,$00
	dc.b	$1b,$1c,$1d,$1e,$1f,$20,$21,$22,$23,$24,$27,$00,$00,$00,$00,$00
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	dc.b	$00,$01,$02,$03,$04,$05,$06,$07,$08,$09,$0a,$0b,$0c,$0d,$0e,$0f
	dc.b	$10,$11,$12,$13,$14,$15,$16,$17,$18,$19,$1a,$00,$00,$00,$00,$00
FadeLinePtr:
	dc.l	LineCops
TextColPtr:
	dc.l	TextCols
TextPalPtr:
	dc.l	TextPals
FadeCount:
	dc.w	$000e
FadeWait:
	dc.w	$0032

PagePause:
	addq.w	#1,PageTime
	rts

*----------------------------------------------------------------------------
* One line after the other: 15 frames of fading and then the next.
*----------------------------------------------------------------------------
FadeLines:
	btst.b	#2,CUSTOM+POTGOR		; right mouse button: stop the clock
	beq.w	PagePause
	tst.w	FadeWait
	beq.s	.skip
	subq.w	#1,FadeWait
	rts
.skip
	cmpi.l	#mt_init+2,FadeLinePtr		; all lines ready?
	beq.s	FadeLinesRts
	addq.w	#1,FadeCount			; next line?
	cmpi.w	#15,FadeCount
	bne.s	.skip2
	addi.l	#20,FadeLinePtr			; 20 bytes in the copperlist
	clr.w	FadeCount
	cmpi.l	#mt_init+2,FadeLinePtr
	beq.s	FadeLinesRts
	lea	TextPals,a0			; find the palette
	move.l	TextColPtr,a1
	clr.w	d0
	move.b	(a1)+,d0
	move.l	a1,TextColPtr
	muls.w	#6,d0
	add.w	d0,a0
	move.l	a0,TextPalPtr
.skip2
	move.l	FadeLinePtr,a0			; 3 colours
	move.l	TextPalPtr,a1
	move.w	#2,d7
.loop
	move.w	(a0),d0
	move.w	(a1)+,d1
	bsr.w	FadeColour
	move.w	d0,(a0)
	addq.w	#4,a0
	dbf	d7,.loop
	move.w	#64,(a0)			; bplcon2: text in front. A black line stays behind the stars

FadeLinesRts:
	rts
