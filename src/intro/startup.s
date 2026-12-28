*----------------------------------------------------------------------
* startup.s - take over the machine
*----------------------------------------------------------------------

*----------------------------------------------------------------------------
* 12 bytes that are copied to address $8. From now on "jmp $8" anywhere in
* the demo makes a reset: exec's Supervisor() calls the RESET code in the
* kickstart. The address after jmp is taken from the library jump table.
*----------------------------------------------------------------------------
ResetCode:
ResetCode2	equ	*+4			; patched by the program
	lea	KickReset,a5
	jmp	$0

Start:
	move.l	ExecBase,a6			; exec
	move.l	ResetCode,Vec_Reset		; move the reset code to $8..
	move.l	ResetCode2,Vec_Reset2
	move.l	-$1c(a6),Vec_Reset3		; ..with the address of Supervisor()
	lea	CUSTOM,a6
	move.l	#BlankCop,COP1LC(a6)		; screen off
	neg.w	COPJMP1(a6)			; any write will do
	bset.b	#1,CIAAPRA			; led off = filter off
	lea	$0.w,a0				; address 0..
	clr.l	(a0)+				; ..clear the first long
	addq.w	#4,a0				; skip execbase
	add.w	#12,a0				; skip the reset code
	move.w	#27,d7
.loop
	move.l	#NoInt,(a0)+			; an rte in all other vectors
	dbf	d7,.loop
	move.l	#$7fff7fff,INTENA(a6)		; all interrupts off, no requests
	move.w	#$7ff,DMACON(a6)		; all dma off
	move.w	#$87f0,DMACON(a6)		; dma on, blitter nasty
	move.l	#$1000000,BLTCON0(a6)		; channels D, D=0 (clear)
	clr.w	BLTDMOD(a6)			; fuld skrald paa alt hukommelse
	move.l	#$484,BLTDPT(a6)		; just after the boot block
	move.w	#0,BLTSIZE(a6)			; size 0 = 1024*64 words
.wblit
	btst.b	#14,DMACONR(a6)
	bne.s	.wblit
	move.l	#$20484,BLTDPT(a6)
	move.w	#0,BLTSIZE(a6)			; 1024 lines x 64 words
.wblit2
	btst.b	#14,DMACONR(a6)
	bne.s	.wblit2
	move.l	#$40484,BLTDPT(a6)
	move.w	#0,BLTSIZE(a6)			; 1024 lines x 64 words
.wblit3
	btst.b	#14,DMACONR(a6)
	bne.s	.wblit3
	move.l	#ClearMem,BLTDPT(a6)		; the last one goes to $80000 exactly
	move.w	#0,BLTSIZE(a6)			; 1024 lines x 64 words
.wblit4
	btst.b	#14,DMACONR(a6)
	bne.s	.wblit4
	move.w	#$400,DMACON(a6)		; blitter not nasty anymore
	lea	LoadNext,sp			; stack below the loader
	move.l	#SuperMode,VEC_TRAP0.w		; trap 0 =
	trap	#0				; supervisor please

*----------------------------------------------------------------------------
* clear the whole memory with the blitter, 128k at a time
*----------------------------------------------------------------------------
SuperMode:
	move.w	#$2000,sr			; interrupts are welcome
	lea	Stack,sp
	movem.l	ClearMem,d0-d7/a0-a5		; clear all registers from cleared memory
	bsr.w	MotorOn				; keep it running until the main program is in
	bsr.w	LoadNext			; cyl 0: load this file again, now all of it
	bsr.s	mt_init				; most samples are not loaded yet, but the patterns are
	move.l	#VBlank,VEC_LEVEL3.w		; and off we go
	move.w	#$c020,INTENA(a6)		; enable VERTB+INTEN
	bsr.w	LoadNext			; cyl 1-3: load the samples while we play them!
	jmp	MainIntro			; and now the intro

*----------------------------------------------------------------------------
* Level 3 interrupt: music, and the intro when it is loaded.
*----------------------------------------------------------------------------
VBlank:
	btst.b	#5,$1f(a6)			; our interrupt?
	beq.s	.skip3
	move.w	#$20,INTREQ(a6)			; clear requests VERTB
	movem.l	d0-d7/a0-a6,-(sp)
	bsr.w	mt_music
	tst.b	IntroState			; is the intro running?
	beq.s	.skip
	jsr	Intro
	bra.s	.skip2
.skip
	cmpi.b	#0,CurSide			; are we loading..
	bne.s	.skip2
	cmpi.b	#4,CurCyl			; ..cylinder 4-9 = the pictures..
	bne.s	.skip2
	move.b	#1,IntroState			; ..yes, then the first 4 are ok: start it
.skip2
	movem.l	(sp)+,d0-d7/a0-a6
.skip3
	rte
IntroState:					; 0 = wait, 1-5 = see Intro
	dc.b	$00
	dc.b	$06
