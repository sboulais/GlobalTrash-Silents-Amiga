*----------------------------------------------------------------------
* light.s - light sourcing
*----------------------------------------------------------------------

*----------------------------------------------------------------------------
* Three sides are enough: a cube has 3 pairs of sides, and we see only one from
* each pair. z of the normal is the light. It is also used to choose
* the palette for the front or the back side.
*----------------------------------------------------------------------------
CubeLight:
	move.w	CubeAngX,LightX			; same angles as the cube
	move.w	CubeAngY,LightY
	lea	CubeNormals,a0
	lea	CubeSinCos,a2
	move.l	ColPtr,a1
	move.w	#2,d7
.loop
	movem.w	(a0)+,d0-d2			; rotate the normal around x..
LightX	equ	*+4				; patched by the program
	movem.w	0(a2),d3-d4
	move.w	d2,d5
	move.w	d1,d6
	muls.w	d3,d6
	muls.w	d4,d2
	sub.l	d6,d2
	asr.l	#8,d2
	muls.w	d3,d5
	muls.w	d4,d1
	add.l	d5,d1
	asr.l	#8,d1
LightY	equ	*+4				; patched by the program
	movem.w	0(a2),d3-d4			; ..and y
	move.w	d0,d6
	move.w	d2,d5
	muls.w	d3,d2
	muls.w	d4,d0
	sub.l	d2,d0
	asr.l	#8,d0
	muls.w	d3,d6
	muls.w	d4,d5
	add.l	d6,d5
	move.l	(a0),a3				; front or back?
	tst.w	d5
	bpl.s	.skip
	move.l	4(a0),a3
	neg.l	d5
.skip
	asr.l	#8,d5				; 0-15
	asr.l	#3,d5
	asl.w	#1,d5
	neg.w	d5				; the palettes are read backwards from the end
	move.w	0(a3,d5.w),(a1)+
	addq.w	#8,a0
	dbf	d7,.loop
	rts
LightOld:					; not used
	dc.w	$0000,$0000,$0000

*----------------------------------------------------------------------------
* normal x,y,z, palette for the front and for the back side. All pointers are
* to the last colour.
*----------------------------------------------------------------------------
CubeNormals:
	dc.w	110,0,0
	dc.l	CubePal6+28,CubePal5+28
	dc.w	0,110,0
	dc.l	CubePal4+28,CubePal3+28
	dc.w	0,0,110
	dc.l	CubePal2+28,CubePal1+28
CubePal1:					; pink
	dc.w	$0fdd,$0fcd,$0ebc,$0dab,$0c9a,$0b89,$0a78,$0967
	dc.w	$0856,$0745,$0634,$0523,$0402,$0311,$0211
CubePal2:					; purple
	dc.w	$0fef,$0edf,$0dcf,$0cbf,$0bae,$0a9d,$098c,$087b
	dc.w	$076a,$0659,$0548,$0437,$0326,$0215,$0214
CubePal3:					; light blue
	dc.w	$0cef,$0bef,$0ade,$09cd,$08bc,$07ab,$069a,$0589
	dc.w	$0478,$0367,$0356,$0245,$0234,$0123,$0112
CubePal4:					; green
	dc.w	$0dfd,$0cfc,$0beb,$0ada,$09c9,$08b8,$07a7,$0696
	dc.w	$0585,$0474,$0363,$0252,$0242,$0131,$0121
CubePal5:					; cyan
	dc.w	$0efd,$0efb,$0dea,$0cd9,$0bc8,$0ab7,$09a6,$0895
	dc.w	$0784,$0673,$0563,$0452,$0342,$0231,$0121
CubePal6:					; yellow
	dc.w	$0fff,$0ffd,$0eec,$0ddb,$0cca,$0bb9,$0aa8,$0997
	dc.w	$0886,$0775,$0664,$0553,$0442,$0331,$0221
