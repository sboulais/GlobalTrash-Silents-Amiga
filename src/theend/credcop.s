*----------------------------------------------------------------------
* credcop.s - copperlist
*----------------------------------------------------------------------

*----------------------------------------------------------------------------
* Dual playfield. The stars are 3 planes, the text 2.
*----------------------------------------------------------------------------
CredCop:
	dc.w	BPL1PTH
StarPl1Hi:
	dc.w	$0006
	dc.w	BPL1PTL
StarPl1Lo:
	dc.w	$8000
	dc.w	BPL3PTH
StarPl2Hi:
	dc.w	$0006
	dc.w	BPL3PTL
StarPl2Lo:
	dc.w	$802a
	dc.w	BPL5PTH
StarPl3Hi:
	dc.w	$0006
	dc.w	BPL5PTL
StarPl3Lo:
	dc.w	$8054
	dc.w	SPR0PTH,$0000
	dc.w	SPR0PTL,$0000
	dc.w	SPR1PTH,$0000
	dc.w	SPR1PTL,$0000
	dc.w	SPR2PTH,$0000
	dc.w	SPR2PTL,$0000
	dc.w	SPR3PTH,$0000
	dc.w	SPR3PTL,$0000
	dc.w	SPR4PTH,$0000
	dc.w	SPR4PTL,$0000
	dc.w	SPR5PTH,$0000
	dc.w	SPR5PTL,$0000
	dc.w	SPR6PTH,$0000
	dc.w	SPR6PTL,$0000
	dc.w	SPR7PTH,$0000
	dc.w	SPR7PTL,$0000
	dc.w	DIWSTRT,$2c81
	dc.w	DIWSTOP,$2cc1
	dc.w	DDFSTRT,$0038
	dc.w	DDFSTOP,$00d0
	dc.w	BPLCON0,$5600			; 5 bitplanes, dual playfield
	dc.w	BPLCON1,$0000
	dc.w	BPLCON2,$0000
	dc.w	BPL1MOD,$0056
	dc.w	BPL2MOD,$0028
	dc.w	COLOR00,$0000
	dc.w	COLOR01
StarCols:
	dc.w	$0446
	dc.w	COLOR02,$0557
	dc.w	COLOR03,$0668
	dc.w	COLOR04,$0779
	dc.w	COLOR05,$088b
	dc.w	COLOR06,$0aac
	dc.w	COLOR07,$0bbe
	dc.w	BPL2PTH
LineCops0:
	dc.w	$0007
	dc.w	BPL2PTL,$0000
	dc.w	BPL4PTH,$0007
	dc.w	BPL4PTL,$0028
	dc.w	$5c01,$fffe			; wait line 92
	dc.w	COLOR09
LineCops:					; colour 9,10,11 and bplcon2 for 20 lines
	dc.w	$0000
	dc.w	COLOR10,$0000
	dc.w	COLOR11,$0000
	dc.w	BPLCON2,$0000
	dc.w	$6401,$fffe			; wait line 100
	dc.w	COLOR09,$0000
	dc.w	COLOR10,$0000
	dc.w	COLOR11,$0000
	dc.w	BPLCON2,$0000
	dc.w	$6c01,$fffe			; wait line 108
	dc.w	COLOR09,$0000
	dc.w	COLOR10,$0000
	dc.w	COLOR11,$0000
	dc.w	BPLCON2,$0000
	dc.w	$7401,$fffe			; wait line 116
	dc.w	COLOR09,$0000
	dc.w	COLOR10,$0000
	dc.w	COLOR11,$0000
	dc.w	BPLCON2,$0000
	dc.w	$7c01,$fffe			; wait line 124
	dc.w	COLOR09,$0000
	dc.w	COLOR10,$0000
	dc.w	COLOR11,$0000
	dc.w	BPLCON2,$0000
	dc.w	$8401,$fffe			; wait line 132
	dc.w	COLOR09,$0000
	dc.w	COLOR10,$0000
	dc.w	COLOR11,$0000
	dc.w	BPLCON2,$0000
	dc.w	$8c01,$fffe			; wait line 140
	dc.w	COLOR09,$0000
	dc.w	COLOR10,$0000
	dc.w	COLOR11,$0000
	dc.w	BPLCON2,$0000
	dc.w	$9401,$fffe			; wait line 148
	dc.w	COLOR09,$0000
	dc.w	COLOR10,$0000
	dc.w	COLOR11,$0000
	dc.w	BPLCON2,$0000
	dc.w	$9c01,$fffe			; wait line 156
	dc.w	COLOR09,$0000
	dc.w	COLOR10,$0000
	dc.w	COLOR11,$0000
	dc.w	BPLCON2,$0000
	dc.w	$a401,$fffe			; wait line 164
	dc.w	COLOR09,$0000
	dc.w	COLOR10,$0000
	dc.w	COLOR11,$0000
	dc.w	BPLCON2,$0000
	dc.w	$ac01,$fffe			; wait line 172
	dc.w	COLOR09,$0000
	dc.w	COLOR10,$0000
	dc.w	COLOR11,$0000
	dc.w	BPLCON2,$0000
	dc.w	$b401,$fffe			; wait line 180
	dc.w	COLOR09,$0000
	dc.w	COLOR10,$0000
	dc.w	COLOR11,$0000
	dc.w	BPLCON2,$0000
	dc.w	$bc01,$fffe			; wait line 188
	dc.w	COLOR09,$0000
	dc.w	COLOR10,$0000
	dc.w	COLOR11,$0000
	dc.w	BPLCON2,$0000
	dc.w	$c401,$fffe			; wait line 196
	dc.w	COLOR09,$0000
	dc.w	COLOR10,$0000
	dc.w	COLOR11,$0000
	dc.w	BPLCON2,$0000
	dc.w	$cc01,$fffe			; wait line 204
	dc.w	COLOR09,$0000
	dc.w	COLOR10,$0000
	dc.w	COLOR11,$0000
	dc.w	BPLCON2,$0000
	dc.w	$d401,$fffe			; wait line 212
	dc.w	COLOR09,$0000
	dc.w	COLOR10,$0000
	dc.w	COLOR11,$0000
	dc.w	BPLCON2,$0000
	dc.w	$dc01,$fffe			; wait line 220
	dc.w	COLOR09,$0000
	dc.w	COLOR10,$0000
	dc.w	COLOR11,$0000
	dc.w	BPLCON2,$0000
	dc.w	$e401,$fffe			; wait line 228
	dc.w	COLOR09,$0000
	dc.w	COLOR10,$0000
	dc.w	COLOR11,$0000
	dc.w	BPLCON2,$0000
	dc.w	$ec01,$fffe			; wait line 236
	dc.w	COLOR09,$0000
	dc.w	COLOR10,$0000
	dc.w	COLOR11,$0000
	dc.w	BPLCON2,$0000
	dc.w	$f401,$fffe			; wait line 244
	dc.w	COLOR09,$0000
	dc.w	COLOR10,$0000
	dc.w	COLOR11,$0000
	dc.w	BPLCON2,$0000
	dc.w	$ffff,$fffe			; end of list
