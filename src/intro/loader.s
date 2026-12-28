*----------------------------------------------------------------------
* loader.s - trackloader
* Trackloader. Reads raw mfm with the hardware, all disks are normal
* amigados format (11 sectors, sync $4489), so they can be made with a
* normal copy program.
*
* LoadNext: load the next file in the list. A file is a number of whole
* cylinders. When the list is out we start again from the top.
*----------------------------------------------------------------------

LoadNext:
	clr.l	d0				; d0 = first cylinder
	clr.w	d1				; d1 = number of cylinders-1
	move.l	LoadPtr,a5
	move.b	(a5)+,d0			; get first cylinder, $ff = end of list
	bpl.s	.skip
	lea	LoadList,a5
	move.b	(a5)+,d0
.skip
	move.b	(a5)+,d1
	move.l	(a5)+,a1			; load address
	bsr.s	SeekCyl				; a1 is counted up by ReadTrack
	bra.s	.skip2
.loop
	bclr.b	#1,CIABPRB			; direction: inwards
	bsr.w	Step
	addq.b	#1,CurCyl
.skip2
	bset.b	#2,CIABPRB			; lower head
	move.b	#0,CurSide			; the intro looks at this one, too
	bsr.w	ReadTrack
	bclr.b	#2,CIABPRB			; upper head
	move.b	#1,CurSide
	bsr.w	ReadTrack
	dbf	d1,.loop
	move.l	a5,LoadPtr			; ready for next time
	rts

MotorOn:
	move.b	#$7d,CIABPRB			; deselect with motor bit low..
	move.b	#$75,CIABPRB			; ..and select df0: motor is latched on
	move.w	#$900,d5			; wait for the motor to spin up
	bsr.w	TimerWait
	rts

MotorOff:
	move.b	#$fd,CIABPRB
	move.b	#$f5,CIABPRB
	rts

SeekCyl:
	move.b	d0,d3				; d0 = wanted cylinder
	sub.b	CurCyl,d0
	beq.s	.skip3				; we are there allready
	bpl.s	.skip
	bset.b	#1,CIABPRB			; direction: outwards
	neg.b	d0
	bra.s	.skip2
.skip
	bclr.b	#1,CIABPRB			; direction: inwards
.skip2
	subq.b	#1,d0				; minus 1 because of the dbf
.loop
	bsr.s	Step
	dbf	d0,.loop
	move.b	d3,CurCyl			; remember where we are
.skip3
	rts

*----------------------------------------------------------------------------
* Never called! The drive is on cylinder 0 after the boot, so there
* was no need for it.
*----------------------------------------------------------------------------
SeekZero:
	bset.b	#1,CIABPRB
.loop
	btst.b	#4,CIAAPRA			; /track0
	beq.s	.skip
	bsr.s	Step
	bra.s	.loop
.skip
	move.b	#0,CurCyl
	rts

Step:
	bclr.b	#0,CIABPRB			; step pulse
	bset.b	#0,CIABPRB
.loop
	btst.b	#5,CIAAPRA			; wait for /rdy
	bne.s	.loop
	rts

*----------------------------------------------------------------------------
* Read one track side to MFMBuf and decode it to a1.
*----------------------------------------------------------------------------
ReadTrack:
	move.w	#$7f00,ADKCON(a6)		; clear all adkcon bits
	move.w	#$8500,ADKCON(a6)		; mfm, sync on word
ReadBuf	equ	*+2				; set by the intro
	move.l	#MFMBuf,DSKPT(a6)		; set by the intro
	move.w	#$1002,INTREQ(a6)		; clear dsksyn and dskblk
	move.w	#$4489,DSKSYNC(a6)
.loop
	btst.b	#4,INTREQR(a6)			; wait until we see a sync word
	beq.s	.loop
	move.w	#$4000,DSKLEN(a6)		; dma off first..
	move.w	#$9d00,DSKLEN(a6)		; ..and write it twice to start
	move.w	#$9d00,DSKLEN(a6)
.loop2
	btst.b	#1,$1f(a6)			; wait for disk block interrupt
	beq.s	.loop2
	move.l	a1,a0				; a0 = where this track goes
	move.l	#$55555555,d7			; mfm mask
DecodeBuf	equ	*+2			; set by the intro
	move.l	#MFMBuf,a2
	move.w	#10,d5				; 11 sectors
.loop3
	cmpi.w	#$4489,(a2)+			; look for the sync
	bne.s	.loop3
	cmpi.w	#$4489,(a2)			; 2 sync words? skip them both
	bne.s	.skip
	addq.w	#2,a2
.skip
	move.l	(a2),d3				; decode the header long: $ff,track,sector,gap
	move.l	4(a2),d4
	and.w	d7,d3
	and.w	d7,d4
	asl.w	#1,d3
	or.w	d4,d3
	asr.w	#8,d3				; only the sector number is left
	move.l	a0,a3
	lsl.w	#8,d3				; *512
	lsl.w	#1,d3
	add.w	d3,a3				; so it does not matter which sector comes first
	lea	$38(a2),a2			; skip rest of the header and the checksums (who needs them)
	moveq	#127,d6
.loop4
	move.l	$200(a2),d3			; even bits are 512 bytes further on
	move.l	(a2)+,d4			; odd bits
	and.l	d7,d4
	and.l	d7,d3
	asl.l	#1,d4
	or.l	d3,d4
	move.l	d4,(a3)+
	dbf	d6,.loop4
	dbf	d5,.loop3
	add.l	#mfm_size,a1			; next track
	rts

*----------------------------------------------------------------------------
* Wait d5 ticks with cia-b timer a
*----------------------------------------------------------------------------
TimerWait:
	move.b	$bfde00,d4
	andi.b	#$c0,d4
	ori.b	#8,d4				; one shot
	move.b	d4,$bfde00
	move.b	#$7f,CIABICR			; no interrupts from here
	move.b	d5,$bfd400			; low byte
	lsr.w	#8,d5
	move.b	d5,$bfd500			; high byte starts the timer
.loop
	btst.b	#0,CIABICR			; timed out?
	beq.s	.loop
	rts

*----------------------------------------------------------------------------
* The files: first cylinder, number of cylinders-1, address
*----------------------------------------------------------------------------
LoadList:					; cyl 0: this file, once more
	dc.b	$00,$00
	dc.l	BootBlock
	dc.b	$01,$02				; cyl 1-3: the rest of the music
	dc.l	BootBlock+$2c00
	dc.b	$04,$05				; cyl 4-9: the intro
	dc.l	BootBlock+$b000
	dc.b	$0a,$18				; cyl 10-34: the main program
	dc.l	MainPrg
	dc.b	$ff				; end of list
CurCyl:						; cylinder the head is on
	dc.b	$00
CurSide:					; 0 = lower, 1 = upper side
	dc.b	$00
	dc.b	$58
LoadPtr:					; next file in the list
	dc.l	LoadList
BlankCop:
	dc.w	COLOR00,$0000
	dc.w	BPLCON0,$0200			; 0 bitplanes
	dc.w	$ffff,$fffe			; end of list
NoInt:						; rte
	dc.w	$4e73
