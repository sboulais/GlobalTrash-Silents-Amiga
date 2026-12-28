*----------------------------------------------------------------------
* data.s - object and copperlist
*----------------------------------------------------------------------

*----------------------------------------------------------------------------
* number of points-1, points x,y,z
*----------------------------------------------------------------------------
CubeObj:
	dc.w	$0007
CubePts:
	dc.w	1000,1000,1000
	dc.w	1000,1000,-1000
	dc.w	1000,-1000,1000
	dc.w	1000,-1000,-1000
	dc.w	-1000,1000,1000
	dc.w	-1000,1000,-1000
	dc.w	-1000,-1000,1000
	dc.w	-1000,-1000,-1000

*----------------------------------------------------------------------------
* number of polygons-1, then flags (bit 13/14 = visible side, bit 4-12 =
* corners-1, bit 0-3 = colour) and the corners, first one also at the end
*----------------------------------------------------------------------------
CubePoly:
	dc.w	$0005
	dc.w	$2031
	dc.l	Points2D,Points2D+1*4,Points2D+3*4,Points2D+2*4,Points2D
	dc.w	$4031
	dc.l	Points2D+4*4,Points2D+5*4,Points2D+7*4,Points2D+6*4,Points2D+4*4
	dc.w	$4032
	dc.l	Points2D,Points2D+1*4,Points2D+5*4,Points2D+4*4,Points2D
	dc.w	$2032
	dc.l	Points2D+2*4,Points2D+3*4,Points2D+7*4,Points2D+6*4,Points2D+2*4
	dc.w	$2033
	dc.l	Points2D,Points2D+2*4,Points2D+6*4,Points2D+4*4,Points2D
	dc.w	$4033
	dc.l	Points2D+1*4,Points2D+3*4,Points2D+7*4,Points2D+5*4,Points2D+1*4
CubeCop:
	dc.w	BPLCON0,$0200			; 0 bitplanes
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
	dc.w	DIWSTRT,$6c71
	dc.w	DIWSTOP,$ecd1
	dc.w	DDFSTRT,$0068
	dc.w	DDFSTOP,$00a0
	dc.w	BPLCON1,$0000
	dc.w	BPLCON2,$0000
	dc.w	COLOR00,$0000
	dc.w	COLOR01,$0000
	dc.w	COLOR02,$0000
	dc.w	COLOR03,$0000
	dc.w	BPL1MOD,$0010
	dc.w	BPL2MOD,$0010
	dc.w	$0100
CubeCon0:					; $2200 when the first picture is ready
	dc.w	$0200
