*----------------------------------------------------------------------
* replay.s - noisetracker replay
* Good old noisetracker replay with 3 changes:
*  - arpeggio finds the period in a table, no divu
*  - vibrato from noisetracker 2.0
*  - mt_master: all volumes are multiplied by it, so we can fade the music
*----------------------------------------------------------------------

mt_init:
	movem.l	d0-d2/a0-a2,-(sp)
	lea	mt_data,a0
	lea	$3b8(a0),a1			; song positions
	moveq	#127,d0				; find the highest pattern number
	moveq	#0,d2
	moveq	#0,d1
.loop
	move.b	(a1)+,d1
	cmp.b	d2,d1
	ble.s	.skip
	move.l	d1,d2
.skip
	dbf	d0,.loop
	addq.b	#1,d2
	asl.l	#Vec_Reset,d2
	asl.l	#2,d2
	lea	4(a1,d2.l),a2			; samples come after the last pattern
	lea	mt_samplestarts(pc),a1
	add.w	#42,a0
	moveq	#30,d0
.loop2
	clr.l	(a2)				; no noise from empty samples
	move.l	a2,(a1)+
	moveq	#0,d1
	move.w	(a0),d1
	asl.l	#1,d1
	add.l	d1,a2
	add.l	#30,a0				; next instrument
	dbf	d0,.loop2
	ori.b	#2,CIAAPRA			; led off
	move.b	#6,mt_speed			; default speed
	moveq	#0,d0
	lea	CUSTOM,a0
	move.w	d0,AUD0VOL(a0)
	move.w	d0,AUD1VOL(a0)
	move.w	d0,AUD2VOL(a0)
	move.w	d0,AUD3VOL(a0)
	clr.b	mt_songpos
	clr.b	mt_counter
	clr.w	mt_pattpos
	movem.l	(sp)+,d0-d2/a0-a2
	rts

mt_end:
	clr.w	CUSTOM+AUD0VOL
	clr.w	CUSTOM+AUD1VOL
	clr.w	CUSTOM+AUD2VOL
	clr.w	CUSTOM+AUD3VOL
	move.w	#$f,CUSTOM+DMACON		; disable AUD0+AUD1+AUD2+AUD3
	rts

mt_music:
	movem.l	d0-d3/a0-a5,-(sp)
	lea	mt_data,a0
	addq.b	#1,mt_counter			; count ticks
	move.b	mt_counter(pc),d0
	cmp.b	mt_speed(pc),d0
	blt.w	mt_checkfx			; not a new line yet
	clr.b	mt_counter			; new line
	lea	mt_data,a0
	lea	$c(a0),a3
	lea	$3b8(a0),a2
	lea	$43c(a0),a0
	moveq	#0,d0
	moveq	#0,d1
	move.b	mt_songpos(pc),d0
	move.b	0(a2,d0.w),d1
	lsl.w	#8,d1
	lsl.w	#2,d1
	add.w	mt_pattpos(pc),d1
	clr.w	mt_dmacon
	lea	CUSTOM+AUD0LC,a5		; channel 1
	lea	mt_voice1(pc),a4
	bsr.w	mt_playvoice
	addq.l	#ExecBase,d1
	lea	CUSTOM+AUD1LC,a5		; channel 2
	lea	mt_voice2(pc),a4
	bsr.w	mt_playvoice
	addq.l	#ExecBase,d1
	lea	CUSTOM+AUD2LC,a5		; channel 3
	lea	mt_voice3(pc),a4
	bsr.w	mt_playvoice
	addq.l	#ExecBase,d1
	lea	CUSTOM+AUD3LC,a5		; channel 4
	lea	mt_voice4(pc),a4
	bsr.w	mt_playvoice
	move.w	mt_dmacon(pc),d0		; any new samples?
	beq.s	.skip
	bsr.w	mt_dmawait			; wait for the dma to stop
	ori.w	#$8000,d0
	move.w	d0,CUSTOM+DMACON		; start all together
	bsr.w	mt_dmawait			; wait again before we set the loops
.skip
	lea	mt_voice1(pc),a4		; set the repeat part
	lea	CUSTOM,a3
	move.l	n_loopstart(a4),AUD0LCH(a3)
	move.w	n_replen(a4),AUD0LEN(a3)
	move.l	n_loopstart+$1c(a4),AUD1LCH(a3)
	move.w	n_replen+$1c(a4),AUD1LEN(a3)
	move.l	n_loopstart+$38(a4),AUD2LCH(a3)
	move.w	n_replen+$38(a4),AUD2LEN(a3)
	move.l	n_loopstart+$54(a4),AUD3LCH(a3)
	move.w	n_replen+$54(a4),AUD3LEN(a3)
	addi.w	#16,mt_pattpos			; next line
	cmpi.w	#$400,mt_pattpos		; 64 lines*16 bytes
	bne.s	mt_exit

mt_nextpos:
	clr.w	mt_pattpos
	clr.b	mt_break
	addq.b	#1,mt_songpos
	andi.b	#$7f,mt_songpos
	move.b	-2(a2),d0
	cmp.b	mt_songpos(pc),d0		; end of song?
	bne.s	mt_exit
	move.b	-1(a2),mt_songpos		; yes, restart position

mt_exit:
	tst.b	mt_break
	bne.s	mt_nextpos
	movem.l	(sp)+,d0-d3/a0-a5
	rts

*----------------------------------------------------------------------------
* wait 4-5 rasterlines
*----------------------------------------------------------------------------
mt_dmawait:
	moveq	#3,d3
.loop
	move.b	CUSTOM+VHPOSR,d2
.loop2
	cmp.b	CUSTOM+VHPOSR,d2
	beq.s	.loop2
	dbf	d3,.loop
	moveq	#8,d2
.loop3
	dbf	d2,.loop3
	rts

mt_checkfx:
	lea	mt_voice1(pc),a4
	lea	CUSTOM+AUD0LC,a5
	move.b	n_volume(a4),d0			; volume*master/128
	muls.w	mt_master,d0
	lsr.w	#7,d0
	move.w	d0,ac_vol(a5)
	bsr.w	mt_checkcom
	lea	mt_voice2(pc),a4
	lea	CUSTOM+AUD1LC,a5
	move.b	n_volume(a4),d0
	muls.w	mt_master,d0
	lsr.w	#7,d0
	move.w	d0,ac_vol(a5)
	bsr.w	mt_checkcom
	lea	mt_voice3(pc),a4
	lea	CUSTOM+AUD2LC,a5
	move.b	n_volume(a4),d0
	muls.w	mt_master,d0
	lsr.w	#7,d0
	move.w	d0,ac_vol(a5)
	bsr.w	mt_checkcom
	lea	mt_voice4(pc),a4
	lea	CUSTOM+AUD3LC,a5
	move.b	n_volume(a4),d0
	muls.w	mt_master,d0
	lsr.w	#7,d0
	move.w	d0,ac_vol(a5)
	bsr.w	mt_checkcom
	bra.w	mt_exit
mt_instroffs:					; instrument number*30
	dc.w	$0000,$001e,$003c,$005a,$0078,$0096,$00b4,$00d2
	dc.w	$00f0,$010e,$012c,$014a,$0168,$0186,$01a4,$01c2
	dc.w	$01e0,$01fe,$021c,$023a,$0258,$0276,$0294,$02b2
	dc.w	$02d0,$02ee,$030c,$032a,$0348,$0366,$0384,$03a2

mt_playvoice:
	move.l	0(a0,d1.l),(a4)			; get the note
	moveq	#0,d2
	move.b	n_cmd(a4),d2
	lsr.b	#4,d2				; instrument number, low nibble
	move.b	(a4),d0				; and high nibble
	andi.b	#$f0,d0
	or.b	d0,d2
	beq.s	mt_setregs
	lea	mt_songpos(pc),a1		; pointers - 4, there is no instrument 0
	asl.w	#2,d2
	move.l	0(a1,d2.l),n_start(a4)
	lsr.w	#1,d2
	move.w	mt_instroffs(pc,d2.w),d2	; offset to the sample info
	move.w	0(a3,d2.w),n_length(a4)
	move.w	2(a3,d2.w),n_volume-1(a4)
	moveq	#0,d3
	move.w	4(a3,d2.w),d3			; repeat offset
	tst.w	d3
	beq.s	mt_noloop			; no loop
	move.l	n_start(a4),d0
	asl.w	#1,d3
	add.l	d3,d0
	move.l	d0,n_loopstart(a4)
	move.w	4(a3,d2.w),d0
	add.w	6(a3,d2.w),d0
	move.w	d0,n_length(a4)
	bra.s	mt_loadregs

mt_noloop:
	move.l	n_start(a4),d0
	add.l	d3,d0
	move.l	d0,n_loopstart(a4)

mt_loadregs:
	move.w	6(a3,d2.w),n_replen(a4)
	moveq	#0,d0
	move.b	n_volume(a4),d0
	muls.w	mt_master,d0			; fade it
	lsr.w	#7,d0
	move.w	d0,ac_vol(a5)

mt_setregs:
	move.w	(a4),d0
	andi.w	#$fff,d0			; period?
	beq.w	mt_checkcom2
	tst.w	n_length(a4)			; empty sample?
	beq.s	mt_nosample
	tst.b	n_volume-1(a4)
	bne.s	mt_nosample
	move.b	n_cmd(a4),d0
	andi.b	#$f,d0
	cmpi.b	#5,d0				; tone portamento + volslide
	beq.s	mt_setport
	cmpi.b	#3,d0				; tone portamento
	beq.s	mt_setport

mt_setperiod:
	move.w	(a4),n_period(a4)
	andi.w	#$fff,n_period(a4)
	move.w	n_dmabit(a4),CUSTOM+DMACON	; stop the dma
	clr.b	n_vibpos(a4)			; restart the vibrato
	move.l	n_start(a4),(a5)		; sample start
	move.w	n_length(a4),ac_len(a5)		; length
	move.w	n_period(a4),ac_per(a5)		; period
	move.w	n_dmabit(a4),d0
	or.w	d0,mt_dmacon			; dma bits to start
	bra.w	mt_checkcom2

mt_nosample:
	move.w	n_dmabit(a4),CUSTOM+DMACON
	bra.w	mt_checkcom2

mt_setport:
	move.w	(a4),d2
	andi.w	#$fff,d2
	move.w	d2,n_wantedper(a4)
	move.w	n_period(a4),d0
	clr.b	n_toneportdir(a4)
	cmp.w	d0,d2
	beq.s	mt_clrport
	bge.w	mt_checkcom2
	move.b	#1,n_toneportdir(a4)		; go up
	bra.w	mt_checkcom2

mt_clrport:
	clr.w	n_wantedper(a4)
	rts

mt_toneport:
	move.b	n_cmdlo(a4),d0
	beq.s	mt_toneslide
	move.b	d0,n_toneportspd(a4)
	clr.b	n_cmdlo(a4)

mt_toneslide:
	tst.w	n_wantedper(a4)
	beq.s	l086c
	moveq	#0,d0
	move.b	n_toneportspd(a4),d0
	tst.b	n_toneportdir(a4)
	bne.s	mt_portup
	add.w	d0,n_period(a4)
	move.w	n_wantedper(a4),d0
	cmp.w	n_period(a4),d0
	bgt.s	mt_setper
	move.w	n_wantedper(a4),n_period(a4)
	clr.w	n_wantedper(a4)

mt_setper:
	move.w	n_period(a4),ac_per(a5)
l086c:
	rts

mt_portup:
	sub.w	d0,n_period(a4)
	move.w	n_wantedper(a4),d0
	cmp.w	n_period(a4),d0
	blt.s	mt_setper
	move.w	n_wantedper(a4),n_period(a4)
	clr.w	n_wantedper(a4)
	move.w	n_period(a4),ac_per(a5)
	rts
mt_sin:						; half a sine
	dc.b	$00,$18,$31,$4a,$61,$78,$8d,$a1
	dc.b	$b4,$c5,$d4,$e0,$eb,$f4,$fa,$fd
	dc.b	$ff,$fd,$fa,$f4,$eb,$e0,$d4,$c5
	dc.b	$b4,$a1,$8d,$78,$61,$4a,$31,$18

mt_vibrato:
	move.b	n_cmdlo(a4),d0
	beq.s	mt_vibra2
	move.b	d0,n_vibcmd(a4)

mt_vibra2:
	move.b	n_vibpos(a4),d0
	lsr.w	#2,d0
	andi.w	#$1f,d0
	moveq	#0,d2
	move.b	mt_sin(pc,d0.w),d2
	move.b	n_vibcmd(a4),d0
	andi.w	#$f,d0
	mulu.w	d0,d2
	lsr.w	#7,d2
	move.w	n_period(a4),d0
	tst.b	n_vibpos(a4)
	bmi.s	.skip
	add.w	d2,d0
	bra.s	.skip2
.skip
	sub.w	d2,d0
.skip2
	move.w	d0,ac_per(a5)
	move.b	n_vibcmd(a4),d0
	lsr.w	#2,d0
	andi.w	#$3c,d0
	add.b	d0,n_vibpos(a4)
	rts
mt_arplist:					; tick modulo 3, no divu here
	dc.b	$00,$01,$02,$00,$01,$02,$00,$01
	dc.b	$02,$00,$01,$02,$00,$01,$02,$00
	dc.b	$01,$02,$00,$01,$02,$00,$01,$02
	dc.b	$00,$01,$02,$00,$01,$02,$00,$01

mt_arpeggio:
	moveq	#0,d0
	move.b	mt_counter(pc),d0
	move.b	mt_arplist(pc,d0.w),d0
	beq.s	.skip3
	cmpi.b	#2,d0
	beq.s	.skip
	moveq	#0,d0
	move.b	n_cmdlo(a4),d0
	lsr.b	#4,d0
	bra.s	.skip2
.skip
	moveq	#0,d0
	move.b	n_cmdlo(a4),d0
	andi.b	#$f,d0
.skip2
	asl.w	#1,d0
	move.w	n_period(a4),d1
	andi.w	#$fff,d1
	lea	mt_periods(pc),a0		; find the note we are playing
	moveq	#36,d2				; 36 notes+1
.loop
	cmp.w	(a0)+,d1
	bge.s	.skip4
	dbf	d2,.loop
.skip3
	move.w	n_period(a4),ac_per(a5)
	rts
.skip4
	move.w	-2(a0,d0.w),ac_per(a5)		; take the one x halfnotes above
	rts

mt_pernop:
	move.w	n_period(a4),ac_per(a5)
	rts

mt_checkcom:
	move.w	n_cmd(a4),d0
	andi.w	#$fff,d0
	beq.s	mt_pernop
	move.b	n_cmd(a4),d0
	andi.b	#$f,d0
	tst.b	d0				; 0 arpeggio
	beq.s	mt_arpeggio
	cmpi.b	#1,d0
	beq.s	mt_portaup			; 1 slide up
	cmpi.b	#2,d0
	beq.s	mt_portadown			; 2 slide down
	cmpi.b	#3,d0
	beq.w	mt_toneport			; 3 tone portamento
	cmpi.b	#4,d0
	beq.w	mt_vibrato			; 4 vibrato
	cmpi.b	#5,d0
	beq.s	mt_portvol			; 5 portamento + volslide
	cmpi.b	#6,d0
	beq.s	mt_vibvol			; 6 vibrato + volslide
	move.w	n_period(a4),ac_per(a5)
	cmpi.b	#10,d0
	beq.s	mt_volslide			; a volslide
	rts

mt_portaup:
	moveq	#0,d0
	move.b	n_cmdlo(a4),d0
	sub.w	d0,n_period(a4)
	move.w	n_period(a4),d0
	cmpi.w	#113,d0
	bpl.s	.skip
	move.w	#113,n_period(a4)		; b-3 is the highest
.skip
	move.w	n_period(a4),ac_per(a5)
	rts

mt_portadown:
	moveq	#0,d0
	move.b	n_cmdlo(a4),d0
	add.w	d0,n_period(a4)
	move.w	n_period(a4),d0
	cmpi.w	#$358,d0
	bmi.s	.skip
	move.w	#$358,n_period(a4)		; c-1 is the lowest
.skip
	move.w	n_period(a4),ac_per(a5)
	rts

mt_vibvol:
	bsr.w	mt_vibra2
	bra.s	mt_volslide

mt_portvol:
	bsr.w	mt_toneslide

mt_volslide:
	moveq	#0,d0
	move.b	n_cmdlo(a4),d0
	lsr.b	#4,d0
	beq.s	mt_voldown
	add.b	d0,n_volume(a4)
	cmpi.b	#64,n_volume(a4)
	bmi.s	.skip
	move.b	#64,n_volume(a4)
.skip
	moveq	#0,d0
	move.b	n_volume(a4),d0
	muls.w	mt_master,d0
	lsr.w	#7,d0
	move.w	d0,ac_vol(a5)
	rts

mt_voldown:
	move.b	n_cmdlo(a4),d0
	andi.b	#$f,d0
	sub.b	d0,n_volume(a4)
	bpl.s	.skip
	clr.b	n_volume(a4)
.skip
	moveq	#0,d0
	move.b	n_volume(a4),d0
	muls.w	mt_master,d0
	lsr.w	#7,d0
	move.w	d0,ac_vol(a5)
	rts

mt_checkcom2:
	move.b	n_cmd(a4),d0
	andi.b	#$f,d0
	cmpi.b	#14,d0
	beq.s	mt_filter			; e led
	cmpi.b	#13,d0
	beq.s	mt_patbreak			; d pattern break
	cmpi.b	#11,d0
	beq.s	mt_songjmp			; b song jump
	cmpi.b	#12,d0
	beq.s	mt_setvol			; c set volume
	cmpi.b	#15,d0
	beq.s	mt_setspeed			; f set speed
	rts

mt_filter:
	move.b	n_cmdlo(a4),d0
	andi.b	#1,d0
	asl.b	#1,d0
	andi.b	#$fd,CIAAPRA
	or.b	d0,CIAAPRA
	rts

mt_patbreak:
	move.b	#1,mt_break
	rts

mt_songjmp:
	move.b	#1,mt_break
	move.b	n_cmdlo(a4),d0
	subq.b	#1,d0
	move.b	d0,mt_songpos
	rts

mt_setvol:
	cmpi.b	#64,n_cmdlo(a4)
	bls.s	.skip
	move.b	#64,n_cmdlo(a4)			; 64 is max
.skip
	moveq	#0,d0
	move.b	n_cmdlo(a4),d0
	muls.w	mt_master,d0
	lsr.w	#7,d0
	move.b	d0,n_volume(a4)			; BUG: the faded volume is saved and faded once more next tick
	move.w	d0,ac_vol(a5)
	rts

mt_setspeed:
	moveq	#0,d0
	move.b	n_cmdlo(a4),d0
	cmpi.b	#31,d0
	bls.s	.skip
	moveq	#31,d0
.skip
	tst.w	d0
	bne.s	.skip2
	moveq	#1,d0				; speed 0 would stop the song
.skip2
	move.b	d0,mt_speed
	rts
mt_periods:					; c-1 to b-3
	dc.w	$0358,$0328,$02fa,$02d0,$02a6,$0280,$025c,$023a,$021a,$01fc,$01e0,$01c5
	dc.w	$01ac,$0194,$017d,$0168,$0153,$0140,$012e,$011d,$010d,$00fe,$00f0,$00e2
	dc.w	$00d6,$00ca,$00be,$00b4,$00aa,$00a0,$0097,$008f,$0087,$007f,$0078,$0071
	dc.w	$0000
mt_speed:
	dc.b	$06
mt_counter:
	dc.b	$00
mt_pattpos:
	dc.w	$0000
mt_songpos:
	dc.b	$00
mt_break:
	dc.b	$00
mt_dmacon:
	dc.w	$0000
mt_samplestarts:				; 31 pointers
	ds.w	62
mt_voice1:
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0001
mt_voice2:
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0002
mt_voice3:
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0004
mt_voice4:
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0008
mt_master:					; 128 = full volume
	dc.w	$0080
mt_data:					; 7 samples, 5 patterns
	incbin	"data/music/mod.intro(hunting)"	; 33172 bytes
