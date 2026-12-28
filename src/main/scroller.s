*----------------------------------------------------------------------
* scroller.s - scroll text and the panel
*----------------------------------------------------------------------

*----------------------------------------------------------------------------
* Smooth scroll with bplcon1, both playfields get the same value. 2 pixels
* every frame. When a letter is in we swap 2 buffers: the text on the other
* one is moved 1 word by the processor, a few lines each frame.
*----------------------------------------------------------------------------
Scroller:
	subi.w	#34,ScrollPos			; 2 pixels
	bpl.w	ScrollCopy2
	addi.w	#$110,ScrollPos			; start again at 15
	move.l	ScrollBuf2,d0			; swap buffers
	move.l	ScrollBufs,ScrollBuf2
	move.l	d0,ScrollBufs
	move.w	d0,ScrPl1Lo
	swap	d0
	move.w	d0,ScrPl1Hi
	swap	d0
	subi.w	#44,d0				; plane 2 is one line higher = shadow
	move.w	d0,ScrPl2Lo
	swap	d0
	move.w	d0,ScrPl2Hi
	clr.w	d0
	move.l	ScrollPtr,a0
	addq.l	#1,ScrollPtr			; next letter
	move.b	(a0)+,d0
	bne.s	.skip
	move.l	#ScrollSpaces,ScrollPtr		; no more text: only spaces from here
	move.b	ScrollEnd,d0
.skip
	lea	CharTab,a0
	move.b	0(a0,d0.w),d0
	beq.w	ScrollSpace
	lea	Font-2,a0			; 16 pixel wide = 1 word
	add.w	d0,a0
	add.w	d0,a0
	move.l	ScrollBufs,a1
	move.w	0(a0),$2a(a1)			; 15 lines, no loop
	move.w	$60(a0),$56(a1)
	move.w	$c0(a0),$82(a1)
	move.w	$120(a0),$ae(a1)
	move.w	$180(a0),$da(a1)
	move.w	$1e0(a0),$106(a1)
	move.w	$240(a0),$132(a1)
	move.w	$2a0(a0),$15e(a1)
	move.w	$300(a0),$18a(a1)
	move.w	$360(a0),$1b6(a1)
	move.w	$3c0(a0),$1e2(a1)
	move.w	$420(a0),$20e(a1)
	move.w	$480(a0),$23a(a1)
	move.w	$4e0(a0),$266(a1)
	move.w	$540(a0),$292(a1)

ScrollCopy1:
	movem.l	ScrollBufs,a0-a1
	addq.w	#2,a0
	move.l	(a0)+,(a1)+			; the first 4 longs
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	movem.l	a0-a1,ScrollSrc
	rts

ScrollCopy2:
	movem.l	ScrollSrc,a0-a1
	move.l	(a0)+,(a1)+			; 23 longs each frame, the rest is done in 7 frames
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	movem.l	a0-a1,ScrollSrc
	rts

ScrollSpace:
	move.l	ScrollBufs,a1
	clr.w	$2a(a1)
	clr.w	$56(a1)
	clr.w	$82(a1)
	clr.w	$ae(a1)
	clr.w	$da(a1)
	clr.w	$106(a1)
	clr.w	$132(a1)
	clr.w	$15e(a1)
	clr.w	$18a(a1)
	clr.w	$1b6(a1)
	clr.w	$1e2(a1)
	clr.w	$20e(a1)
	clr.w	$23a(a1)
	clr.w	$266(a1)
	clr.w	$292(a1)
	bra.w	ScrollCopy1
PanelCnt:
	dc.w	$1000

*----------------------------------------------------------------------------
* Fade the panel and the scroll text to black.
*----------------------------------------------------------------------------
PanelOut:
	subq.b	#1,PanelCnt
	clr.w	d1
	lea	PanelCols,a0
	move.w	#30,d7				; 31 colours
.loop
	move.w	(a0),d0
	bsr.w	FadeColour
	move.w	d0,(a0)
	addq.w	#4,a0
	dbf	d7,.loop
	lea	BarCols,a0			; bars above and below the panel
	lea	BarCols2,a1
	move.w	#7,d7
.loop2
	move.w	(a0),d0
	bsr.w	FadeColour
	move.w	d0,(a0)
	move.w	d0,(a1)
	addq.w	#8,a0
	addq.w	#8,a1
	dbf	d7,.loop2
	move.w	ScrTopCol,d0			; scroll text
	bsr.w	FadeColour
	move.w	d0,ScrTopCol
	move.w	d0,ScrTopCol2
	move.w	#13,d7				; 14 lines with 2 colours
	lea	ScrCols,a0
.loop3
	move.w	(a0),d0
	bsr.w	FadeColour
	move.w	d0,(a0)
	move.w	d0,4(a0)
	move.w	8(a0),d0
	bsr.w	FadeColour
	move.w	d0,8(a0)
	add.w	#16,a0
	dbf	d7,.loop3
	rts

*----------------------------------------------------------------------------
* Copper list 1: panel, bars, jump to list 2 (the part), and when we come back
* scroll text. The trick is that the lists point at each other: before the
* jump cop1lc is changed to PanelCop2, so copjmp1 at the end of the part's list
* comes back there. The last thing we do is to set it back for next frame.
*----------------------------------------------------------------------------
PanelCop:
	dc.w	SPR0PTH,Spr0>>16,SPR0PTL,Spr0&$ffff
	dc.w	SPR1PTH,Spr1>>16,SPR1PTL,Spr1&$ffff
	dc.w	SPR2PTH,Spr2>>16,SPR2PTL,Spr2&$ffff
	dc.w	SPR3PTH,Spr3>>16,SPR3PTL,Spr3&$ffff
	dc.w	SPR4PTH,Spr4>>16,SPR4PTL,Spr4&$ffff
	dc.w	SPR5PTH,Spr5>>16,SPR5PTL,Spr5&$ffff
	dc.w	SPR6PTH,Spr6>>16,SPR6PTL,Spr6&$ffff
	dc.w	SPR7PTH,$0000
	dc.w	SPR7PTL,$0000
	dc.w	DIWSTRT,$2c61
	dc.w	DIWSTOP,$2cd1
	dc.w	DDFSTRT,$0030
	dc.w	DDFSTOP,$00d8
	dc.w	BPLCON0,$5200			; 5 bitplanes
	dc.w	BPLCON1,$0000
	dc.w	BPLCON2,$0000
	dc.w	BPL1MOD,$0000
	dc.w	BPL2MOD,$0000
	dc.w	BPL1PTH,$0002
	dc.w	BPL2PTH,$0002
	dc.w	BPL3PTH,$0002
	dc.w	BPL4PTH,$0002
	dc.w	BPL5PTH,$0002
	dc.w	BPL1PTL,$7702
	dc.w	BPL2PTL,$8202
	dc.w	BPL3PTL,$8d02
	dc.w	BPL4PTL,$9802
	dc.w	BPL5PTL,$a302
	dc.w	COLOR00,$0000
	dc.w	$2ae1,$fffe			; wait line 42
	dc.w	COLOR01
PanelCols:
	dc.w	$0000
	dc.w	COLOR02,$0000
	dc.w	COLOR03,$0000
	dc.w	COLOR04,$0000
	dc.w	COLOR05,$0000
	dc.w	COLOR06,$0000
	dc.w	COLOR07,$0000
	dc.w	COLOR08,$0000
	dc.w	COLOR09,$0000
	dc.w	COLOR10,$0000
	dc.w	COLOR11,$0000
	dc.w	COLOR12,$0000
	dc.w	COLOR13,$0000
	dc.w	COLOR14,$0000
	dc.w	COLOR15,$0000
	dc.w	COLOR16,$0000
	dc.w	COLOR17,$0000
	dc.w	COLOR18,$0000
	dc.w	COLOR19,$0000
	dc.w	COLOR20,$0000
	dc.w	COLOR21,$0000
	dc.w	COLOR22,$0000
	dc.w	COLOR23,$0000
	dc.w	COLOR24,$0000
	dc.w	COLOR25,$0000
	dc.w	COLOR26,$0000
	dc.w	COLOR27,$0000
	dc.w	COLOR28,$0000
	dc.w	COLOR29,$0000
	dc.w	COLOR30,$0000
	dc.w	COLOR31,$0000
BarPos:
	dc.w	$6c07,$fffe			; wait line 108
	dc.w	BPLCON0,$0200			; 0 bitplanes
	dc.w	COLOR00
BarCols:
	dc.w	$0000
	dc.w	$6d07,$fffe			; wait line 109
	dc.w	COLOR00,$0000
	dc.w	$6e07,$fffe			; wait line 110
	dc.w	COLOR00,$0000
	dc.w	$6f07,$fffe			; wait line 111
	dc.w	COLOR00,$0000
	dc.w	$7007,$fffe			; wait line 112
	dc.w	COLOR00,$0000
	dc.w	$7107,$fffe			; wait line 113
	dc.w	COLOR00,$0000
	dc.w	$7207,$fffe			; wait line 114
	dc.w	COLOR00,$0000
	dc.w	$7307,$fffe			; wait line 115
	dc.w	COLOR00,$0000
	dc.w	COP1LCH,PanelCop2>>16,COP1LCL,PanelCop2&$ffff
	dc.w	COPJMP2,$0000
PanelCop2:
	dc.w	$1407,$fffe			; wait line 20
	dc.w	BPLCON0,$0200			; 0 bitplanes
	dc.w	COLOR00
BarCols2:
	dc.w	$0000
	dc.w	$1507,$fffe			; wait line 21
	dc.w	COLOR00,$0000
	dc.w	$1607,$fffe			; wait line 22
	dc.w	COLOR00,$0000
	dc.w	$1707,$fffe			; wait line 23
	dc.w	COLOR00,$0000
	dc.w	$1807,$fffe			; wait line 24
	dc.w	COLOR00,$0000
	dc.w	$1907,$fffe			; wait line 25
	dc.w	COLOR00,$0000
	dc.w	$1a07,$fffe			; wait line 26
	dc.w	COLOR00,$0000
	dc.w	$1b07,$fffe			; wait line 27
	dc.w	COLOR00,$0000
	dc.w	BPL1MOD,$0002
	dc.w	BPL2MOD,$0002
	dc.w	DIWSTRT,$2c81
	dc.w	DIWSTOP,$2cc1
	dc.w	DDFSTRT,$0030
	dc.w	DDFSTOP,$00d0
	dc.w	BPLCON1
ScrollPos:
	dc.w	$0010
	dc.w	BPLCON2,$0000
	dc.w	BPL1PTH
ScrPl1Hi:
	dc.w	$0002
	dc.w	BPL1PTL
ScrPl1Lo:
	dc.w	$d98a
	dc.w	BPL2PTH
ScrPl2Hi:
	dc.w	$0002
	dc.w	BPL2PTL
ScrPl2Lo:
	dc.w	$d98a
	dc.w	COLOR01
ScrTopCol:
	dc.w	$0548
	dc.w	COLOR02
ScrTopCol2:
	dc.w	$0548
	dc.w	COLOR03,$0000
	dc.w	$1c07,$fffe			; wait line 28
	dc.w	COLOR00,$0000
	dc.w	BPLCON0,$2200			; 2 bitplanes
	dc.w	$1e07,$fffe			; wait line 30
	dc.w	COLOR01
ScrCols:
	dc.w	$0769
	dc.w	COLOR03,$0769
	dc.w	COLOR02,$0224
	dc.w	$1f07,$fffe			; wait line 31
	dc.w	COLOR01,$098a
	dc.w	COLOR03,$098a
	dc.w	COLOR02,$0325
	dc.w	$2007,$fffe			; wait line 32
	dc.w	COLOR01,$0bac
	dc.w	COLOR03,$0bac
	dc.w	COLOR02,$0436
	dc.w	$2107,$fffe			; wait line 33
	dc.w	COLOR01,$0dce
	dc.w	COLOR03,$0dce
	dc.w	COLOR02,$0547
	dc.w	$2207,$fffe			; wait line 34
	dc.w	COLOR01,$0fef
	dc.w	COLOR03,$0fef
	dc.w	COLOR02,$0547
	dc.w	$22e1,$fffe			; wait line 34
	dc.w	COLOR01,$0fff
	dc.w	COLOR03,$0fff
	dc.w	COLOR02,$0547
	dc.w	$23e1,$fffe			; wait line 35
	dc.w	COLOR01,$0fff
	dc.w	COLOR03,$0fff
	dc.w	COLOR02,$0547
	dc.w	$24e1,$fffe			; wait line 36
	dc.w	COLOR01,$0fef
	dc.w	COLOR03,$0fef
	dc.w	COLOR02,$0547
	dc.w	$25e1,$fffe			; wait line 37
	dc.w	COLOR01,$0dce
	dc.w	COLOR03,$0dce
	dc.w	COLOR02,$0547
	dc.w	$26e1,$fffe			; wait line 38
	dc.w	COLOR01,$0bac
	dc.w	COLOR03,$0bac
	dc.w	COLOR02,$0547
	dc.w	$27e1,$fffe			; wait line 39
	dc.w	COLOR01,$098a
	dc.w	COLOR03,$098a
	dc.w	COLOR02,$0547
	dc.w	$28e1,$fffe			; wait line 40
	dc.w	COLOR01,$0769
	dc.w	COLOR03,$0769
	dc.w	COLOR02,$0436
	dc.w	$29e1,$fffe			; wait line 41
	dc.w	COLOR01,$0548
	dc.w	COLOR03,$0548
	dc.w	COLOR02,$0325
	dc.w	$2ae1,$fffe			; wait line 42
	dc.w	COLOR01,$0000
	dc.w	COLOR03,$0000
	dc.w	COLOR02,$0224
	dc.w	COP1LCH,PanelCop>>16,COP1LCL,PanelCop&$ffff
	dc.w	$ffff,$fffe			; end of list
