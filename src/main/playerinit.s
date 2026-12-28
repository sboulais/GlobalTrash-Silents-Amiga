*----------------------------------------------------------------------
* playerinit.s - start of the music
*----------------------------------------------------------------------

np_init:
	move.l	np_module,a4
	lea	CUSTOM,a5			; custom chips
	lea	np_ptrs,a6
	moveq	#2,d0				; 3 offsets in the header
	moveq	#0,d1
	move.l	a4,a3
.loop
	add.w	(a4)+,a3
	move.l	a3,(a6)+
	dbf	d0,.loop
	move.w	(a4)+,d0			; length of the notes: here come the samples
	add.l	d0,a3
	move.l	VEC_LEVEL6.w,(a6)+		; save the interrupt vector
	move.l	#$1060100,(a6)+			; counter 1, speed 6, no break
	move.l	d1,(a6)+
	move.w	d1,(a6)+
	move.l	#np_fxup,(a6)+			; 8 effects, every tick
	move.l	#np_fxdown,(a6)+
	move.l	#np_fxtoneport,(a6)+
	move.l	#np_fxvibrato,(a6)+
	move.l	#np_fxportvol,(a6)+
	move.l	#np_fxvibvol,(a6)+
	move.l	#np_fxvolslide,(a6)+
	move.l	#np_fxarpeggio,(a6)+
	move.l	#np_fxjump,(a6)+		; 5 effects, new line
	move.l	#np_fxvolume,(a6)+
	move.l	#np_fxbreak,(a6)+
	move.l	#np_fxfilter,(a6)+
	move.l	#np_fxspeed,(a6)+
	move.l	a4,a6				; end of the instruments
	add.w	-8(a4),a6
	sub.w	#12,a6
.loop2
	move.l	a3,(a4)				; offsets -> addresses
	move.l	a3,a2
	move.l	d1,d0
	move.w	$e(a4),d0
	add.l	d0,a2
	move.l	a2,8(a4)
	move.w	4(a4),d0			; next sample
	add.w	d0,d0
	add.l	d0,a3
	add.w	#16,a4
	cmp.l	a4,a6
	bne.s	.loop2
	bset.b	#1,CIAAPRA			; led off
	move.w	d1,AUD0VOL(a5)
	move.w	d1,AUD1VOL(a5)
	move.w	d1,AUD2VOL(a5)
	move.w	d1,AUD3VOL(a5)
	lea	CIABPRA,a0			; cia-b
	move.b	#127,$d00(a0)			; no interrupts from it
	move.b	d6,$e00(a0)
	move.b	#$ef,$400(a0)			; timer a = $00ef
	move.b	d6,$500(a0)
	move.b	#$81,$d00(a0)			; timer a interrupt on
	move.w	#$2000,INTREQ(a5)		; level 6 on
	move.w	#$a000,INTENA(a5)
	rts
