*----------------------------------------------------------------------
* player.s - the music player
*----------------------------------------------------------------------

*----------------------------------------------------------------------------
* Player for modules packed with noisepacker. Only new notes are started here,
* the loops are set by a timer interrupt so we never wait for the dma.
*
* Offsets from np_vars (a6):
*   0 tick counter  1 speed  2 pattern break flag  4 dma bits
*   6 position in song  8 position in pattern (3 bytes per note)
*   $a  8 effects for every tick   $2a  5 effects for a new line
*----------------------------------------------------------------------------
np_module:					; module that is playing
	dc.l	ModAddr

np_music:
	moveq	#0,d6				; d6 is always 0
	lea	CUSTOM+AUD3LC,a4
	lea	np_vars(pc),a6
	subq.b	#1,(a6)				; next line?
	bhi.w	np_effects			; no, only effects
	lea	np_ptrs(pc),a3			; position list, pattern list, note data
	move.l	(a3)+,a0
	add.w	6(a6),a0
	move.w	(a0),d0
	move.l	(a3)+,a0
	add.w	d0,a0
	move.l	(a3)+,a1
	add.w	8(a6),a1
	lea	np_chans(pc),a2			; 4 channels of 6 bytes
	moveq	#8,d0				; dma bit, start with channel 4
	moveq	#0,d5				; collect dma bits

np_channel:
	moveq	#0,d1
	move.w	(a0)+,d1			; every channel has its own pattern: saves a lot of memory
	lea	0(a1,d1.l),a3
	move.b	(a3)+,d1			; note*2 + high bit of instrument
	move.b	(a3)+,d3			; instrument + command
	move.b	(a3)+,d4			; command parameter
	move.b	d3,d7
	lsr.b	#4,d7
	move.b	d1,d2
	andi.w	#1,d2
	beq.s	.skip
	moveq	#16,d2
.skip
	or.b	d7,d2				; instrument?
	beq.s	.skip2
	move.b	d2,1(a2)
.skip2
	andi.w	#$f,d3
	move.b	d3,2(a2)
	move.b	d4,3(a2)
	andi.w	#$fe,d1
	beq.w	np_nonote			; note?
	move.w	np_periodjmp(pc,d1.w),d7	; get the period
	subq.w	#3,d3				; tone portamento
	beq.w	np_setport
	subq.w	#2,d3				; tone portamento + volslide
	beq.w	np_setport
	move.b	d1,(a2)				; remember it for the arpeggio
	move.w	d7,$18(a2)
	move.b	d6,$31(a2)			; reset vibrato
	or.w	d0,d5				; start this channel
	move.l	np_module,a3
	subq.w	#8,a3
	tst.b	d2				; new instrument?
	bne.s	np_newinst
	move.b	1(a2),d2			; no, take the old one
	lsl.w	#4,d2
	add.w	d2,a3
	move.l	(a3)+,(a4)			; sample start
	move.w	(a3)+,ac_len(a4)		; length
	addq.w	#2,a3				; don't touch the volume
	move.l	(a3)+,$48(a2)			; loop start and length for the timer interrupt
	move.w	(a3)+,$4c(a2)

*----------------------------------------------------------------------------
* Trick: the bra is entry 0 in the period table
*----------------------------------------------------------------------------
np_periodjmp:
	bra.s	np_newfx
np_periods:
	dc.w	$0358,$0328,$02fa,$02d0,$02a6,$0280,$025c,$023a,$021a,$01fc,$01e0,$01c5
	dc.w	$01ac,$0194,$017d,$0168,$0153,$0140,$012e,$011d,$010d,$00fe,$00f0,$00e2
	dc.w	$00d6,$00ca,$00be,$00b4,$00aa,$00a0,$0097,$008f,$0087,$007f,$0078,$0071

np_newinst:
	lsl.w	#4,d2
	add.w	d2,a3
	move.l	(a3)+,(a4)
	move.w	(a3)+,ac_len(a4)
	move.w	(a3)+,4(a2)			; volume
	move.l	(a3)+,$48(a2)
	move.w	(a3)+,$4c(a2)
	addq.w	#5,d3

np_nonote:
	subq.w	#5,d3

np_newfx:
	subq.w	#6,d3
	bmi.s	np_setper			; effects $b-$f only work on a new line
	add.w	d3,d3
	add.w	d3,d3
	move.l	$2a(a6,d3.w),a3
	jmp	(a3)

np_setper:
	move.w	$18(a2),ac_per(a4)
	move.w	4(a2),d1
	mulu.w	np_master,d1			; volume*master/64
	lsr.w	#6,d1
	move.w	d1,ac_vol(a4)

np_nextchan:
	addq.w	#6,a2				; from channel 4 down to 1
	sub.w	#16,a4
	lsr.w	#1,d0
	bne.w	np_channel
	move.w	d5,CUSTOM+DMACON		; stop the samples
	ori.w	#$8000,d5			; and this will start them again
	move.w	d5,4(a6)
	move.b	1(a6),(a6)
	move.l	#np_timer1,VEC_LEVEL6.w		; ..in the timer interrupt
	move.b	#$19,$bfde00			; go! one shot, ca. 1/3 ms
	move.l	np_ptrs(pc),a0
	bset.b	#0,2(a6)			; pattern break?
	beq.s	.skip
	addq.w	#3,8(a6)			; next note
	cmpi.w	#192,8(a6)			; 64*3 bytes
	bne.s	np_rts
.skip
	move.w	d6,8(a6)			; next position
	addq.w	#2,6(a6)
	move.w	6(a6),d0
	cmp.w	-4(a0),d0			; end of song?
	bne.s	np_rts
	move.w	-2(a0),6(a6)			; start again
	cmpi.l	#ModAddr,np_module		; always true: there is only one module left. In
	beq.s	np_rts
	move.l	#ModAddr,np_module		; the old days there must have been a jingle first
	move.l	np_oldvec,VEC_LEVEL6.w
	jsr	np_init
	move.b	#1,np_vars

np_rts:
	rts

np_fxvolume:
	move.b	d4,5(a2)
	bra.w	np_setper

np_fxbreak:
	move.w	d6,2(a6)
	bra.w	np_setper

np_fxjump:
	move.w	d6,2(a6)
	move.b	d4,7(a6)
	bra.w	np_setper

np_fxspeed:
	move.b	d4,1(a6)
	bra.w	np_setper

np_fxfilter:
	andi.b	#$fd,CIAAPRA
	or.b	d4,CIAAPRA
	bra.w	np_setper

np_setport:
	move.b	d6,$1e(a2)
	move.w	d7,$1a(a2)
	cmp.w	$18(a2),d7
	beq.s	np_clrport
	bge.w	np_nextchan
	move.b	#1,$1e(a2)			; slide up
	bra.w	np_nextchan

np_clrport:
	move.w	d6,$1a(a2)
	bra.w	np_nextchan

np_effects:
	lea	np_chans(pc),a0
	moveq	#3,d0

np_nextfx:
	moveq	#0,d1
	move.b	2(a0),d1			; command*4
	beq.s	np_fxnext
	subq.w	#8,d1				; only the first 8
	bhi.s	np_fxnext
	addq.w	#7,d1
	add.w	d1,d1
	add.w	d1,d1
	move.l	$a(a6,d1.w),a3
	jmp	(a3)

np_fxnext:
	addq.w	#6,a0
	sub.w	#16,a4
	dbf	d0,np_nextfx
	rts

np_fxup:
	moveq	#0,d2
	move.b	3(a0),d2
	sub.w	d2,$18(a0)
	cmpi.w	#113,$18(a0)			; b-3 is the highest
	bpl.s	.skip
	move.w	#113,$18(a0)
.skip
	move.w	$18(a0),ac_per(a4)
	bra.s	np_fxnext

np_fxdown:
	moveq	#0,d2
	move.b	3(a0),d2
	add.w	d2,$18(a0)
	cmpi.w	#$358,$18(a0)			; c-1 is the lowest
	bmi.s	.skip
	move.w	#$358,$18(a0)
.skip
	move.w	$18(a0),ac_per(a4)
	bra.s	np_fxnext

np_fxarpeggio:
	moveq	#0,d2
	move.b	(a6),d2
	sub.b	1(a6),d2
	neg.b	d2
	move.b	np_arplist(pc,d2.w),d2		; tick modulo 3 from a list
	beq.s	.skip4
	subq.b	#2,d2
	beq.s	.skip
	move.b	3(a0),d2
	lsr.w	#3,d2
	andi.w	#$e,d2
	bra.s	.skip2
.skip
	move.b	3(a0),d2
	andi.w	#$f,d2
	add.w	d2,d2
.skip2
	add.b	(a0),d2
	cmpi.w	#72,d2				; ups, too high
	bls.s	.skip3
	moveq	#72,d2
.skip3
	lea	np_periodjmp(pc),a3
	move.w	0(a3,d2.w),ac_per(a4)
	bra.w	np_fxnext
.skip4
	move.w	$18(a0),ac_per(a4)
	bra.w	np_fxnext
np_arplist:
	dc.b	$00,$01,$02,$00,$01,$02,$00,$01
	dc.b	$02,$00,$01,$02,$00,$01,$02,$00
	dc.b	$01,$02,$00,$01,$02,$00,$01,$02
	dc.b	$00,$01,$02,$00,$01,$02,$00,$01
np_sin:
	dc.b	$00,$18,$31,$4a,$61,$78,$8d,$a1
	dc.b	$b4,$c5,$d4,$e0,$eb,$f4,$fa,$fd
	dc.b	$ff,$fd,$fa,$f4,$eb,$e0,$d4,$c5
	dc.b	$b4,$a1,$8d,$78,$61,$4a,$31,$18

np_fxvibrato:
	move.b	3(a0),d3
	beq.s	np_fxvibvol
	move.b	d3,$30(a0)

np_fxvibvol:
	move.b	$31(a0),d3
	lsr.b	#2,d3
	andi.w	#$1f,d3
	moveq	#0,d2
	move.b	np_sin(pc,d3.w),d2
	move.b	$30(a0),d3
	andi.w	#$f,d3
	mulu.w	d3,d2
	lsr.w	#7,d2
	move.w	$18(a0),d3
	tst.b	$31(a0)
	bmi.s	.skip
	add.w	d2,d3
	bra.s	.skip2
.skip
	sub.w	d2,d3
.skip2
	move.w	d3,ac_per(a4)
	move.b	$30(a0),d3
	lsr.b	#2,d3
	andi.w	#$3c,d3
	add.b	d3,$31(a0)
	cmpi.b	#20,d1				; vibrato + volslide?
	bne.w	np_fxnext

np_fxvolslide:
	move.b	3(a0),d2
	add.b	d2,5(a0)
	bmi.s	.skip2
	cmpi.b	#64,5(a0)
	bmi.s	.skip
	move.w	#64,4(a0)
.skip
	move.w	4(a0),ac_vol(a4)
	bra.w	np_fxnext
.skip2
	move.w	d6,4(a0)
	move.w	4(a0),ac_vol(a4)
	bra.w	np_fxnext

np_fxtoneport:
	move.b	3(a0),d2
	beq.s	np_fxportvol
	move.b	d2,$1d(a0)

np_fxportvol:
	move.w	$1a(a0),d2
	beq.s	.skip2
	move.w	$1c(a0),d3
	tst.b	$1e(a0)
	bne.s	.skip3
	add.w	d3,$18(a0)
	cmp.w	$18(a0),d2
	bgt.s	.skip
	move.w	d2,$18(a0)
	move.w	d6,$1a(a0)
.skip
	move.w	$18(a0),ac_per(a4)
.skip2
	cmpi.b	#16,d1
	beq.s	np_fxvolslide
	bra.w	np_fxnext
.skip3
	sub.w	d3,$18(a0)
	cmp.w	$18(a0),d2
	blt.s	.skip
	move.w	d2,$18(a0)
	move.w	d6,$1a(a0)
	move.w	$18(a0),ac_per(a4)
	cmpi.b	#16,d1
	beq.w	np_fxvolslide
	bra.w	np_fxnext

*----------------------------------------------------------------------------
* Cia-b timer: first shot starts the samples..
*----------------------------------------------------------------------------
np_timer1:
	tst.b	CIABICR				; clear the interrupt
	move.b	#$19,$bfde00			; once more
	move.l	#np_timer2,VEC_LEVEL6.w
	move.w	np_dma(pc),CUSTOM+DMACON	; dma on
	move.w	#$2000,CUSTOM+INTREQ		; clear requests EXTER
	rte

*----------------------------------------------------------------------------
* ..second shot sets the loops
*----------------------------------------------------------------------------
np_timer2:
	tst.b	CIABICR
	move.l	a6,-(sp)
	lea	np_loops(pc),a6
	move.l	(a6)+,CUSTOM+AUD3LC
	move.w	(a6)+,CUSTOM+AUD3LEN
	move.l	(a6)+,CUSTOM+AUD2LC
	move.w	(a6)+,CUSTOM+AUD2LEN
	move.l	(a6)+,CUSTOM+AUD1LC
	move.w	(a6)+,CUSTOM+AUD1LEN
	move.l	(a6)+,CUSTOM+AUD0LC
	move.w	(a6)+,CUSTOM+AUD0LEN
	move.w	#$2000,CUSTOM+INTREQ		; clear requests EXTER
	move.l	np_oldvec(pc),VEC_LEVEL6.w	; put the old vector back
	move.l	(sp)+,a6
	rte
np_ptrs:					; position list, pattern list, notes
	dc.l	$00000000
	dc.l	$00000000
	dc.l	$00000000
np_oldvec:
	dc.l	$00000000
np_vars:
	dc.b	$00,$00,$00,$00
np_dma:
	dc.w	$0000
	dc.w	$0000,$0000
np_fxtab:
	dc.l	$00000000
	dc.l	$00000000
	dc.l	$00000000
	dc.l	$00000000
	dc.l	$00000000
	dc.l	$00000000
	dc.l	$00000000
	dc.l	$00000000
np_newfxtab:
	dc.l	$00000000
	dc.l	$00000000
	dc.l	$00000000
	dc.l	$00000000
	dc.l	$00000000
np_chans:					; 4*18 bytes
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
np_loops:					; start.l, length.w for each channel
	dc.w	$0000,$0000,$0000
	dc.w	$0000,$0000,$0000
	dc.w	$0000,$0000,$0000
	dc.w	$0000,$0000,$0000

*----------------------------------------------------------------------------
* Level 3 interrupt for the start, music only.
*----------------------------------------------------------------------------
IrqMusic:
	btst.b	#5,CUSTOM+INTREQR+1
	beq.s	.skip
	movem.l	d0-d7/a0-a6,-(sp)
	movem.l	CleanRegs,d0-d7/a0-a6		; clean registers
	bsr.w	np_music
	move.w	#$20,CUSTOM+INTREQ		; clear requests VERTB
	movem.l	(sp)+,d0-d7/a0-a6
.skip
	rte
	dc.w	$0000
