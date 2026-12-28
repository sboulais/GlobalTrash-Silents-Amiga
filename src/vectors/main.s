*----------------------------------------------------------------------
* main.s - main loop and scenes
*----------------------------------------------------------------------

Vectors:
	movem.l	d0-d7/a0-a6,-(sp)		; a0 = where to put our interrupt routine
	move.l	a0,a2
	move.w	#1,VecTimer			; first scene starts at once
	move.l	NewList,NewListEnd		; lists of stored lines
	move.l	OldList,OldListEnd
	lea	WorkScr,a0			; clear work screen
	move.w	#$3fff,d7
.loop
	clr.l	(a0)+
	dbf	d7,.loop
	lea	Mul46Neg,a3			; y*46
	clr.l	d3
	move.w	#158,d4
.loop2
	move.w	d3,(a3)+
	addi.w	#46,d3
	dbf	d4,.loop2
	movem.l	VecRegs,d0-d7/a0-a1/a3-a5	; clear the registers
	move.l	#VecCopOff,COP2LC(a6)
	move.l	#VecIrq,(a2)			; go
	bsr.s	NewObject
	movem.l	(sp)+,d0-d7/a0-a6
	rts

NewObject:
	lea	ClrScr,a0			; clear screen
	move.w	#$3fff,d7
.loop
	clr.l	(a0)+
	dbf	d7,.loop
	move.l	#VecCop,COP2LC(a6)
ObjPtr	equ	*+2				; patched by the program
	move.l	#ObjTube,a0			; written by the scene
	move.l	a0,VecObject			; the interrupt wants to know which object it is
	lea	VecCols,a1			; 7 colours
	move.w	#6,d7
.loop2
	move.w	(a0)+,(a1)
	addq.w	#4,a1
	dbf	d7,.loop2
	lea	CircleBuf,a2
	move.w	(a0)+,d1			; number of the first circle point
	move.l	a0,a3
	move.l	(a0)+,a0			; surface list
	lea	PointBuf,a4
	move.w	d1,d2
	lsl.w	#2,d2
	add.w	d2,a4
	addq.w	#6,a3				; the points of the circles are put after the others
	muls.w	#6,d1
	add.w	d1,a3
	move.w	(a0)+,d7			; number of surfaces

*----------------------------------------------------------------------------
* Look for circles and make polygons of them. The polygon gets 16 pointers to
* 16 new points, and the surface list is changed to use it.
*----------------------------------------------------------------------------
ObjSurface:
	addq.w	#6,a0
	move.l	(a0)+,a1			; what is it?
	move.w	(a1)+,d0
	cmpi.w	#2,d0				; 2 = circle
	bne.w	VecNextSurf
	move.l	a2,-4(a0)			; use the new polygon instead
	clr.l	(a2)+
	move.w	#$60f0,d0			; 16 corners, always visible
	add.w	(a1)+,d0
	move.w	d0,(a2)+
	move.w	#15,d6
	move.l	a4,a5
.loop
	move.l	a5,(a2)+			; 16 pointers
	addq.w	#4,a5
	dbf	d6,.loop
	move.l	a4,(a2)+			; and the first once more
	move.l	a5,a4
	move.w	#15,d6
	lea	SinCos,a5
	clr.w	d3
	move.w	$a(a1),AngleX			; tilt
	move.w	$c(a1),AngleY
	move.w	$e(a1),AngleZ

VecCircle:
	addi.w	#$100,d3			; next angle
	andi.w	#$ffc,d3
	move.w	d3,d4
	addi.w	#$400,d4			; + 90 degrees
	andi.w	#$ffc,d4
	clr.l	d5
	move.w	0(a5,d4.w),d5
	move.w	0(a5,d3.w),d4
	muls.w	6(a1),d4			; * radius
	muls.w	8(a1),d5
	asr.l	#8,d4
	asr.l	#8,d5
	movem.l	d0-d6/a2,-(sp)
	lea	SinCos,a2
	move.l	d4,d0
	move.l	d5,d1
	clr.l	d2
	bsr.w	RotatePoint			; rotate with the tilt
	asr.l	#6,d0
	asr.l	#4,d0
	asr.l	#1,d5
	asr.l	#6,d6
	asr.l	#4,d6
	add.w	(a1),d0				; + centre
	move.w	d0,(a3)+
	add.w	2(a1),d5
	move.w	d5,(a3)+
	add.w	4(a1),d6
	move.w	d6,(a3)+
	movem.l	(sp)+,d0-d6/a2
	dbf	d6,VecCircle

VecNextSurf:
	dbf	d7,ObjSurface
	bra.w	VecTime

*----------------------------------------------------------------------------
* One frame: wait for the interrupt, then rotate, erase, draw.
*----------------------------------------------------------------------------
VecLoop:
	tst.b	VecFrame			; new frame?
	beq.s	VecLoop
	move.w	VecAngleX,AngleX		; angles into the code
	move.w	VecAngleY,AngleY
	move.w	VecAngleZ,AngleZ
	move.l	VecPosX,PosX			; position into the code
	move.l	VecPosY,PosY
	move.l	VecPosZ,PosZ
	andi.w	#$ffc,AngleX
	andi.w	#$ffc,AngleY
	andi.w	#$ffc,AngleZ
	bsr.w	DoFadeBlink			; fade..
	bsr.w	DoFadeOut
	bsr.w	TubeColours			; colours of the tube
	bsr.w	ObjShutter			; shutter of the disk
	bsr.w	SwapScreens			; swap screens
	bsr.w	ClearScreen			; clear
	bsr.w	DrawObject			; draw all
.wblit
	btst.b	#14,DMACONR(a6)
	bne.s	.wblit
	move.b	VecFrame,LastFrame
	clr.b	VecFrame
	bra.w	VecTime

VecNewObj:
	move.l	#VecCopOff,COP2LC(a6)
	bra.w	NewObject

VecEnd:
	move.l	a0,ScenePtr			; keep the place for the next call
	rts

VecTime:
	tst.w	VecTimer			; time for the next line in the scene?
	bpl.w	VecLoop
	clr.b	FadeOutOn
	clr.b	FadeBlinkOn
	move.l	ScenePtr,a0
	move.w	(a0)+,d0			; get command
	bmi.w	VecEnd
	cmpi.b	#2,d0				; 2 = fade screen out
	beq.w	VecFadeOut
	cmpi.b	#3,d0				; 3 = fade the blinking colours
	beq.w	VecFadeBlink
	tst.b	d0				; 1 = new speeds, 0 = new object
	bne.w	VecSpeeds
	move.l	(a0)+,ObjPtr			; object
	move.l	(a0)+,VecPosX			; position x,y,z
	move.l	(a0)+,VecPosY
	move.l	(a0)+,VecPosZ
	move.w	(a0)+,VecAngleX			; angles
	move.w	(a0)+,VecAngleY
	move.w	(a0)+,VecAngleZ
	move.w	(a0)+,SpeedAX			; speeds are written into the interrupt
	move.w	(a0)+,SpeedAY
	move.w	(a0)+,SpeedAZ
	move.l	(a0)+,SpeedX			; movement
	move.l	(a0)+,SpeedY
	move.l	(a0)+,SpeedZ
	move.w	(a0)+,CentreX			; middle of the rotation
	move.w	(a0)+,CentreY
	move.w	(a0)+,CentreZ
	move.w	(a0)+,VecTimer			; how many frames
	move.l	a0,ScenePtr
	bra.w	VecNewObj

*----------------------------------------------------------------------------
* Only for the floppy disk: wait, then push the metal shutter open and let it
* jump back. Points 0-25 are the shutter.
*----------------------------------------------------------------------------
ObjShutter:
	cmpi.l	#ObjDisk,VecObject
	bne.w	ShutterRts
	tst.w	ShutterCnt2
	bne.w	ShutterWait			; wait 100 frames first
	subi.w	#1,ShutterCnt
	bmi.w	ShutterBack
	lea	ShutterPts,a0
	cmpi.w	#-40,(a0)			; far enough?
	beq.w	ShutterRts
	move.w	#25,d7
.loop
	addi.w	#15,(a0)
	addq.w	#6,a0
	dbf	d7,.loop
	move.w	ShutterZ,d0			; a line follows
	cmpi.w	#30,d0
	bmi.w	.skip
	move.w	#30,d0
.skip
	move.w	d0,ShutterZ3
	move.w	d0,ShutterZ2
	rts

ShutterBack:
	lea	ShutterPts,a0
	cmpi.w	#-100,(a0)
	beq.w	ShutterRts
	move.w	#25,d7
.loop
	subi.w	#30,(a0)
	addq.w	#6,a0
	dbf	d7,.loop
	move.w	ShutterZ,d0
	cmpi.w	#30,d0
	bmi.w	.skip
	move.w	#30,d0
.skip
	move.w	d0,ShutterZ2
	move.w	d0,ShutterZ3
	rts

ShutterRts:
	rts

*----------------------------------------------------------------------------
* Only for the tube: run its colours through a list, one step each frame.
*----------------------------------------------------------------------------
TubeColours:
	cmpi.l	#ObjTube,VecObject
	bne.w	.skip3
	move.l	TubeColPtr,a0
	tst.w	(a0)
	bpl.w	.skip
	lea	TubeCols,a0
	move.l	a0,TubeColPtr
.skip
	move.w	#6,d7
	lea	VecCols,a1
.loop
	move.w	(a0)+,d0
	bpl.w	.skip2
	lea	TubeCols,a0
	move.w	(a0)+,d0
.skip2
	move.w	d0,(a1)
	addq.w	#4,a1
	dbf	d7,.loop
	addq.l	#2,TubeColPtr
.skip3
	rts
TubeColPtr:
	dc.l	TubeCols
TubeCols:
	dc.w	$0478,$0489,$05ab,$08de,$0eee,$0ddd,$0ccc,$0bbb
	dc.w	$0aaa,$0999,$0444,$0000,$0444,$0888,$0777,$0666
	dc.w	$0555,$0444,$0333,$0222,$0111,$0000,$0111,$0222
	dc.w	$0333,$0455,$0566,$ffff

ShutterWait:
	subq.w	#1,ShutterCnt2
	rts
ShutterCnt:
	dc.w	$000f
ShutterCnt2:
	dc.w	$0064

VecSpeeds:
	move.w	(a0)+,SpeedAX
	move.w	(a0)+,SpeedAY
	move.w	(a0)+,SpeedAZ
	move.l	(a0)+,SpeedX
	move.l	(a0)+,SpeedY
	move.l	(a0)+,SpeedZ
	move.w	(a0)+,CentreX
	move.w	(a0)+,CentreY
	move.w	(a0)+,CentreZ
	move.w	(a0)+,VecTimer
	move.l	a0,ScenePtr
	bra.w	VecLoop

VecFadeOut:
	move.w	#16,VecTimer
	move.l	a0,ScenePtr
	move.b	#1,FadeOutOn
	bra.w	VecLoop

VecFadeBlink:
	move.w	#48,VecTimer
	move.l	a0,ScenePtr
	move.b	#1,FadeBlinkOn
	bra.w	VecLoop
ScenePtr:
	dc.l	Scene1
FadeBlinkOn:
	dc.b	$00
	dc.b	$ff
VecTimer:
	dc.w	$0001
LastFrame:
	dc.w	$0000

DoFadeOut:
	tst.b	FadeOutOn
	beq.w	FadeRts
	lea	VecCols,a0			; 7 colours
	move.w	#6,d7
	clr.w	d1
.loop
	move.w	(a0),d0
	bsr.w	FadeColour
	move.w	d0,(a0)
	addq.w	#4,a0
	dbf	d7,.loop
	rts

DoFadeBlink:
	tst.b	FadeBlinkOn
	beq.w	.skip
	lea	TubeCols,a0
	clr.w	d1
.loop
	move.w	(a0),d0
	cmpi.w	#-1,d0
	beq.w	.skip
	bsr.w	FadeColour
	move.w	d0,(a0)+
	bra.w	.loop
.skip
	rts

FadeColour:
	movem.l	d2-d3,-(sp)
	move.w	d0,d2
	move.w	d1,d3
	lsr.w	#8,d3
	lsr.w	#8,d2
	cmp.b	d3,d2
	bmi.s	.skip
	beq.s	.skip2
	subi.w	#$200,d0
.skip
	addi.w	#$100,d0
.skip2
	move.b	d0,d2
	move.b	d1,d3
	andi.w	#$f0,d2
	andi.w	#$f0,d3
	cmp.w	d3,d2
	bmi.s	.skip3
	beq.s	.skip4
	subi.b	#32,d0
.skip3
	addi.b	#16,d0
.skip4
	move.b	d0,d2
	move.b	d1,d3
	andi.b	#$f,d2
	andi.b	#$f,d3
	cmp.b	d3,d2
	bmi.s	.skip5
	beq.s	.skip6
	subi.b	#2,d0
.skip5
	addi.b	#1,d0
.skip6
	movem.l	(sp)+,d2-d3
	rts

FadeRts:
	rts
FadeOutOn:
	dc.w	$00ff
