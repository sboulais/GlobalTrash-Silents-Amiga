*----------------------------------------------------------------------
* data1.s - copperlist and interrupt
*----------------------------------------------------------------------
ScrPtr:
	dc.l	ClrScr
ScrPtr2:
	dc.l	ClrScr+$8000
	dc.w	$4e75				; rts
VecCopOff:
	dc.w	$7407,$fffe			; wait line 116
	dc.w	COLOR00,$0000
	dc.w	BPLCON0,$0200			; 0 bitplanes
	dc.w	$ffe1,$fffe			; wait line 255
	dc.w	COPJMP1,$0000
VecCop:
	dc.w	DDFSTRT,$0030
	dc.w	DDFSTOP,$00d8
	dc.w	BPLCON1,$0000
	dc.w	BPLCON2,$0000
	dc.w	BPL1MOD,$0002
	dc.w	BPL2MOD,$0002
	dc.w	BPL1PTH
VecPl1Hi:
	dc.w	$0007
	dc.w	BPL2PTH
VecPl2Hi:
	dc.w	$0007
	dc.w	BPL3PTH
VecPl3Hi:
	dc.w	$0007
	dc.w	BPL1PTL
VecPl1Lo:
	dc.w	$8000
	dc.w	BPL2PTL
VecPl2Lo:
	dc.w	$9c92
	dc.w	BPL3PTL
VecPl3Lo:
	dc.w	$b924
	dc.w	COLOR01
VecCols:
	dc.w	$000f
	dc.w	COLOR02,$00f0
	dc.w	COLOR03,$0f0f
	dc.w	COLOR04,$0f00
	dc.w	COLOR05,$00ff
	dc.w	COLOR06
VecCol6:
	dc.w	$0650
	dc.w	COLOR07
VecCol7:
	dc.w	$09f0
	dc.w	BPLCON0,$0200			; 0 bitplanes
	dc.w	DIWSTRT,$7461
	dc.w	DIWSTOP,$34d1
	dc.w	$7407,$fffe			; wait line 116
	dc.w	COLOR00,$0000
	dc.w	BPLCON0,$3200			; 3 bitplanes
	dc.w	$ffe1,$fffe			; wait line 255
	dc.w	$1307,$fffe			; wait line 19
	dc.w	BPLCON0,$0200			; 0 bitplanes
	dc.w	COPJMP1,$0000

*----------------------------------------------------------------------------
* Called from the interrupt in the main program. The speeds are constants in
* the code, written by the scene. This is why nothing jerks when the drawing
* takes 2 or 3 frames: the angles always run with 50 Hz.
*----------------------------------------------------------------------------
VecIrq:
	move.b	#1,VecFrame
	subi.w	#1,VecTimer
SpeedAX	equ	*+2				; patched by the program
	addi.w	#16,VecAngleX
SpeedAY	equ	*+2				; patched by the program
	addi.w	#8,VecAngleY
SpeedAZ	equ	*+2				; patched by the program
	addi.w	#16,VecAngleZ
SpeedX	equ	*+2				; patched by the program
	addi.l	#0,VecPosX
SpeedY	equ	*+2				; patched by the program
	addi.l	#0,VecPosY
SpeedZ	equ	*+2				; patched by the program
	addi.l	#0,VecPosZ
	cmpi.l	#ObjTube,VecObject		; the tube changes shape
	beq.w	MorphTube
	cmpi.l	#ObjShip1,VecObject		; both spaceships have blinking lights
	beq.w	BlinkLights
	cmpi.l	#ObjShip2,VecObject
	beq.w	BlinkLights
	cmpi.l	#ObjPlane,VecObject		; and the plane has hot engines
	beq.w	CycleColour
	rts
BlinkToggle:
	dc.w	$00ff

BlinkLights:
	eori.b	#1,BlinkToggle
	beq.w	BlinkLight2
	move.l	Light1Ptr,a0
	move.w	(a0)+,d0
	bpl.w	.skip
	lea	Light1Cols,a0
	move.w	(a0),d0
.skip
	move.w	d0,VecCol6
	move.l	a0,Light1Ptr
	rts

BlinkLight2:
	move.l	Light2Ptr,a0
	move.w	(a0)+,d0
	bpl.w	.skip
	lea	Light2Cols,a0
	move.w	(a0),d0
.skip
	move.w	d0,VecCol7
	move.l	a0,Light2Ptr
	rts
Light1Ptr:
	dc.l	Light1Cols
Light2Ptr:
	dc.l	Light2Cols
Light1Cols:
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0f07
	dc.w	$0d06,$0b05,$0904,$0603,$0402,$0201,$ffff
Light2Cols:
	dc.w	$079d,$0569,$058c,$0569,$079d,$0569,$058c,$0569
	dc.w	$067a,$0569,$058c,$0569,$058c,$0458,$078b,$0458
	dc.w	$ffff

CycleColour:
	move.l	CyclePtr,a0
	move.w	(a0)+,d0
	bpl.w	.skip
	lea	CycleCols,a0
	move.w	(a0)+,d0
.skip
	move.w	d0,VecCol7
	move.l	a0,CyclePtr
	rts
CyclePtr:
	dc.l	CycleCols
CycleCols:
	dc.w	$0f00,$0f10,$0f20,$0f30,$0f40,$0f50,$0f60,$0f70
	dc.w	$0f80,$0f90,$0fa0,$0fb0,$0fc0,$0fd0,$0fe0,$0ff0
	dc.w	$0ff0,$0fe0,$0fd0,$0fc0,$0fb0,$0fa0,$0f90,$0f80
	dc.w	$0f70,$0f60,$0f50,$0f40,$0f30,$0f20,$0f10,$0f00
	dc.w	$ffff

*----------------------------------------------------------------------------
* Morphing! This is a tube of 7 rings with 8 points. Every ring has a
* radius and a z, and both move towards the next shape in 129 steps.
*----------------------------------------------------------------------------
MorphTube:
	tst.w	MorphWait			; rest between two shapes
	beq.w	.skip
	subq.w	#1,MorphWait
	rts
.skip
	lea	TubePoints,a0			; points in the object
	lea	ShapeNow,a2
	lea	ShapeNext,a3
	move.w	#6,d7				; 7 rings
.loop
	lea	RingPoints,a1
	move.w	(a3)+,d0			; radius
	sub.w	(a2),d0
	muls.w	MorphStep,d0
	asr.l	#8,d0
	add.w	(a2)+,d0
	move.w	(a3)+,d1			; z
	sub.w	(a2),d1
	muls.w	MorphStep,d1
	asr.l	#8,d1
	add.w	(a2)+,d1
	move.w	#7,d6				; 8 points
.loop2
	move.w	d0,d2
	move.w	d0,d3
	muls.w	(a1)+,d2			; circle * radius
	muls.w	(a1)+,d3
	asr.l	#8,d2
	asr.l	#8,d3
	move.w	d2,(a0)+
	move.w	d3,(a0)+
	move.w	d1,(a0)+
	dbf	d6,.loop2
	dbf	d7,.loop
	addi.w	#2,MorphStep			; next step
	cmpi.w	#$102,MorphStep
	bne.w	.skip3
	clr.w	MorphStep			; ready: the new shape is now the old one
	move.w	#64,MorphWait
	lea	ShapeNow,a0
	lea	ShapeNext,a1
	move.w	#6,d7
.loop3
	move.l	(a1)+,(a0)+
	dbf	d7,.loop3
	move.w	#6,d7
	move.l	ShapePtr,a1			; and get the next
	tst.w	(a1)
	bpl.w	.skip2
	lea	Shapes,a1
.skip2
	move.l	(a1)+,(a0)+
	dbf	d7,.skip2
	move.l	a1,ShapePtr
.skip3
	rts
MorphStep:
	dc.w	$0000
MorphWait:
	dc.w	$0100
ShapeNow:					; radius,z for 7 rings
	dc.w	256,-300
	dc.w	256,-200
	dc.w	256,-100
	dc.w	256,0
	dc.w	256,100
	dc.w	256,200
	dc.w	256,300
ShapeNext:
	dc.w	256,-300
	dc.w	384,-200
	dc.w	256,-100
	dc.w	192,0
	dc.w	256,100
	dc.w	384,200
	dc.w	256,300
ShapePtr:
	dc.l	Shapes
Shapes:
	dc.w	96,-350,160,-120,256,-100,320,-50,320,50,160,70,96,350
	dc.w	32,-300,144,-200,256,-100,368,0,256,100,144,200,32,300
	dc.w	320,-300,320,-170,192,-50,64,25,192,100,320,170,320,300
	dc.w	99,-370,246,-294,348,-162,384,0,348,162,246,294,99,370
	dc.w	256,-300,256,-200,256,-100,256,0,256,100,256,200,256,300
	dc.w	-1
RingPoints:					; circle with 8 points
	dc.w	256,0
	dc.w	192,192
	dc.w	0,256
	dc.w	-192,192
	dc.w	-256,0
	dc.w	-192,-192
	dc.w	0,-256
	dc.w	192,-192
VecAngleX:
	dc.w	$0c00
VecAngleY:
	dc.w	$0000
VecAngleZ:
	dc.w	$0000
VecPosX:
	dc.l	$00000000
VecPosY:
	dc.l	$00000000
VecPosZ:
	dc.l	$00002710
SinCos:						; sin,cos,sin,cos.. 256 = 1.0
	incbin	"data/tables/sincos_1024x2w.bin"	; 4096 bytes
VecRegs:					; cleared registers
	ds.w	15
VecFrame:
	dc.b	$00
	dc.b	$00
VecObject:
	dc.l	$00000000
	ds.w	9
NewList:
	dc.l	CircleBuf+4444
NewListEnd:
	dc.l	CircleBuf+4444
OldList:
	dc.l	PointBuf
OldListEnd:
	dc.l	PointBuf
	dc.w	$0000
NoPolys:
	dc.w	$0000
GotFirst:
	dc.w	$0000
PolyPtr:
	dc.l	$00000000
SizeX1:
	dc.w	$0000
SizeY1:
	dc.w	$0000
SizeX2:
	dc.w	$0000
SizeY2:
	dc.w	$0000
OldX1:
	dc.w	$0000
OldY1:
	dc.w	$0000
OldX2:
	dc.w	$0000
OldY2:
	dc.w	$0000
PolyCnt:
	dc.w	$0000
