*----------------------------------------------------------------------
* data.s - copperlist and object
*----------------------------------------------------------------------
TslCop:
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
	dc.w	$2007,$fffe			; wait line 32
	dc.w	DIWSTRT,$2c71
	dc.w	DIWSTOP,$2cd1
	dc.w	DDFSTRT,$0030
	dc.w	DDFSTOP,$00d8
	dc.w	BPLCON0,$0200			; 0 bitplanes
	dc.w	BPLCON1,$0000
	dc.w	BPLCON2,$0000
	dc.w	COLOR00,$0000
	dc.w	COLOR01
TslCols:
	dc.w	$0000
	dc.w	COLOR02,$0000
	dc.w	COLOR03,$0000
	dc.w	COLOR04,$0000
	dc.w	COLOR05,$0000
	dc.w	COLOR06,$0000
	dc.w	COLOR07,$0000
	dc.w	COLOR08
TslCols2:
	dc.w	$0000
	dc.w	COLOR09
TslCol9:
	dc.w	$0000
	dc.w	COLOR10
TslCol10:
	dc.w	$0000
	dc.w	COLOR11
TslCol11:
	dc.w	$0000
	dc.w	COLOR12
TslCol12:
	dc.w	$0000
	dc.w	COLOR13
TslCol13:
	dc.w	$0000
	dc.w	COLOR14
TslCol14:
	dc.w	$0000
	dc.w	COLOR15
TslCol15:
	dc.w	$0000
	dc.w	BPL1PTH
TslPl1Hi:
	dc.w	$0000
	dc.w	BPL2PTH
TslPl2Hi:
	dc.w	$0000
	dc.w	BPL3PTH
TslPl3Hi:
	dc.w	$0000
	dc.w	BPL4PTH
TslPl4Hi:
	dc.w	$0000
	dc.w	BPL1PTL
TslPl1Lo:
	dc.w	$0000
	dc.w	BPL2PTL
TslPl2Lo:
	dc.w	$0000
	dc.w	BPL3PTL
TslPl3Lo:
	dc.w	$0000
	dc.w	BPL4PTL
TslPl4Lo:
	dc.w	$0000
	dc.w	BPL1MOD
	dc.b	$00
TslMod1:
	dc.b	$00
	dc.w	BPL2MOD
	dc.b	$00
TslMod2:
	dc.b	$00
	dc.w	BPLCON0
TslCon0:
	dc.b	$02
	dc.b	$00
	dc.w	$ffff,$fffe			; end of list
TslSinCos:					; sin,cos.. 256 = 1.0
	incbin	"data/tables/sincos_1024x2w.bin"	; 4096 bytes

*----------------------------------------------------------------------------
* type, planes, 15 colours, number of points-1, points x,y,z
*----------------------------------------------------------------------------
TslObj:
	dc.w	$0000,$0004
	dc.w	$0bbc,$0bbc,$0bbc,$0bbc,$0bbc,$0bbc,$0bbc,$0eef
	dc.w	$0eef,$0eef,$0eef,$0eef,$0eef,$0eef,$0eef
	dc.w	$0030
TslPts:
	dc.w	-700,250,100
	dc.w	-700,150,100
	dc.w	-400,150,100
	dc.w	-400,-250,100
	dc.w	200,-250,100
	dc.w	200,32,100
	dc.w	-100,48,100
	dc.w	-100,150,100
	dc.w	300,150,100
	dc.w	300,-250,100
	dc.w	700,-250,100
	dc.w	700,-150,100
	dc.w	400,-150,100
	dc.w	400,250,100
	dc.w	-200,250,100
	dc.w	-200,-32,100
	dc.w	100,-48,100
	dc.w	100,-150,100
	dc.w	-300,-150,100
	dc.w	-300,250,100
	dc.w	-700,250,-100
	dc.w	-700,150,-100
	dc.w	-400,150,-100
	dc.w	-400,-250,-100
	dc.w	200,-250,-100
	dc.w	200,32,-100
	dc.w	-100,48,-100
	dc.w	-100,150,-100
	dc.w	300,150,-100
	dc.w	300,-250,-100
	dc.w	700,-250,-100
	dc.w	700,-150,-100
	dc.w	400,-150,-100
	dc.w	400,250,-100
	dc.w	-200,250,-100
	dc.w	-200,-32,-100
	dc.w	100,-48,-100
	dc.w	100,-150,-100
	dc.w	-300,-150,-100
	dc.w	-300,250,-100
	dc.w	200,34,100
	dc.w	-100,52,100
	dc.w	-200,-34,100
	dc.w	100,-52,100
	dc.w	200,34,-100
	dc.w	-100,52,-100
	dc.w	-200,-34,-100
	dc.w	100,-52,-100
TslCamera:					; the camera looks at this point
	dc.w	0,0
TslCameraZ:
	dc.w	0

*----------------------------------------------------------------------------
* number of polygons-1, then flags (bit 13/14 = visible side, bit 4-12 =
* corners-1, bit 0-3 = colour) and the corners, first one also at the end.
*----------------------------------------------------------------------------
TslPoly:
	dc.w	$0011
	dc.w	$2034
	dc.l	TslPoints,TslPoints+1*4,TslPoints+21*4,TslPoints+20*4,TslPoints
	dc.w	$2034
	dc.l	TslPoints+10*4,TslPoints+11*4,TslPoints+31*4,TslPoints+30*4,TslPoints+10*4
	dc.w	$2034
	dc.l	TslPoints+2*4,TslPoints+3*4,TslPoints+23*4,TslPoints+22*4,TslPoints+2*4
	dc.w	$2034
	dc.l	TslPoints+12*4,TslPoints+13*4,TslPoints+33*4,TslPoints+32*4,TslPoints+12*4
	dc.w	$2032
	dc.l	TslPoints+4*4,TslPoints+5*4,TslPoints+25*4,TslPoints+24*4,TslPoints+4*4
	dc.w	$2032
	dc.l	TslPoints+14*4,TslPoints+15*4,TslPoints+35*4,TslPoints+34*4,TslPoints+14*4
	dc.w	$2052
	dc.l	TslPoints+45*4,TslPoints+26*4,TslPoints+6*4,TslPoints+41*4,TslPoints+7*4,TslPoints+27*4
	dc.l	TslPoints+45*4
	dc.w	$2052
	dc.l	TslPoints+47*4,TslPoints+36*4,TslPoints+16*4,TslPoints+43*4,TslPoints+17*4,TslPoints+37*4
	dc.l	TslPoints+47*4
	dc.w	$2031
	dc.l	TslPoints+8*4,TslPoints+9*4,TslPoints+29*4,TslPoints+28*4,TslPoints+8*4
	dc.w	$2031
	dc.l	TslPoints+18*4,TslPoints+19*4,TslPoints+39*4,TslPoints+38*4,TslPoints+18*4
	dc.w	$2035
	dc.l	TslPoints+1*4,TslPoints+2*4,TslPoints+22*4,TslPoints+21*4,TslPoints+1*4
	dc.w	$2035
	dc.l	TslPoints+11*4,TslPoints+12*4,TslPoints+32*4,TslPoints+31*4,TslPoints+11*4
	dc.w	$2032
	dc.l	TslPoints+6*4,TslPoints+26*4,TslPoints+25*4,TslPoints+5*4,TslPoints+6*4
	dc.w	$2032
	dc.l	TslPoints+16*4,TslPoints+36*4,TslPoints+35*4,TslPoints+15*4,TslPoints+16*4
	dc.w	$2033
	dc.l	TslPoints+7*4,TslPoints+8*4,TslPoints+28*4,TslPoints+27*4,TslPoints+7*4
	dc.w	$2033
	dc.l	TslPoints+17*4,TslPoints+18*4,TslPoints+38*4,TslPoints+37*4,TslPoints+17*4
	dc.w	$4158
	dc.l	TslPoints,TslPoints+1*4,TslPoints+2*4,TslPoints+3*4,TslPoints+4*4,TslPoints+5*4
	dc.l	TslPoints+40*4,TslPoints+41*4,TslPoints+7*4,TslPoints+8*4,TslPoints+9*4,TslPoints+10*4
	dc.l	TslPoints+11*4,TslPoints+12*4,TslPoints+13*4,TslPoints+14*4,TslPoints+15*4,TslPoints+42*4
	dc.l	TslPoints+43*4,TslPoints+17*4,TslPoints+18*4,TslPoints+19*4,TslPoints
	dc.w	$2158
	dc.l	TslPoints+20*4,TslPoints+21*4,TslPoints+22*4,TslPoints+23*4,TslPoints+24*4,TslPoints+25*4
	dc.l	TslPoints+44*4,TslPoints+45*4,TslPoints+27*4,TslPoints+28*4,TslPoints+29*4,TslPoints+30*4
	dc.l	TslPoints+31*4,TslPoints+32*4,TslPoints+33*4,TslPoints+34*4,TslPoints+35*4,TslPoints+46*4
	dc.l	TslPoints+47*4,TslPoints+37*4,TslPoints+38*4,TslPoints+39*4,TslPoints+20*4
