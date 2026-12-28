*----------------------------------------------------------------------------
* tsl.s - GLOBAL TRASH: the TSL logo
* The turning TSL logo. Assembled first and included in src/main.s as a binary,
* which copies it to $58000 when the picture has left the memory.
*
* This is the older brother of src/vectors.s and src/cube.s: one object, 4
* bitplanes, 352 pixels wide and 256 lines high. The points have 3 bits below the
* dot, so slow movements look smooth.
*
* The left mouse button stops this part!
*----------------------------------------------------------------------------

	include	"src/hardware.i"

Mul192Neg	equ	$59f26		; y*192 from line -128, at the end of the code
Mul192		equ	$5a026
TslPoints	equ	$5a128		; x,y on the screen
TslCentre	equ	$5a1e8		; the last point
TslEdgeList	equ	$5a1ec		; pointers to the colours of the edges
TslEdges	equ	$5a3ac		; 2 pointers and the colour
TslBuf1		equ	$5b14c
TslBuf2		equ	$5b94c
TslWork		equ	$5c000		; the outlines, 384x256x4
TslScr1		equ	$68000
TslScr2		equ	$74000

	org	$58000

	include	"src/tsl/main.s"	; start and main loop
	include	"src/tsl/flash.s"	; colours
	include	"src/tsl/lines.s"	; hidden surfaces, clip and lines
	include	"src/tsl/rotate.s"	; copy, rotate and move
	include	"src/tsl/data.s"	; copperlist and object
