*----------------------------------------------------------------------------
* cube.s - GLOBAL TRASH: the rubber cube
* The rubber cube from the start of the demo. Assembled first and included in
* src/main.s as a binary, because it runs at $40000.
*
* How the rubber works: the cube itself is a normal filled vector cube, a new
* one every frame. But we keep the last 57 pictures ($1000 bytes each, from
* $47000 to $80000) and the copper sets new bitplane pointers on EVERY line.
* So each line can show another moment in time! Two sines decide how old
* the picture is on each line: the cube bends like rubber when it turns, and
* when it stands still it is a normal cube again.
* The 3 colours are light sourced, so they must be just as old as the line.
*----------------------------------------------------------------------------

	include	"src/hardware.i"

CubeCopList	equ	$41b5a		; copperlist, made at the start
ColRing		equ	$42b5e		; 3 colours for each of the 57 pictures
ColRingEnd	equ	$42cb4
Mul96Neg	equ	$42cb4		; y*96 from line -64
Mul96		equ	$42d34
Points2D	equ	$42db4		; x,y on the screen
EdgeList	equ	$435ba		; pointers to the colours of the edges
Edges		equ	$4361e		; 2 pointers and the colour
LineBuf1	equ	$4391e
LineBuf2	equ	$43b1e		; end of the second list, and how old each line is
WorkScr		equ	$44000		; the cube is made here, 2 planes
WorkScrEnd	equ	$46fde		; last word of the 128x128 we need
Ring		equ	$47000		; 57 pictures, 128x128x2
RingEnd		equ	$80000
RINGSIZE	equ	RingEnd-Ring

	org	$40000

	include	"src/cube/main.s"	; start and main loop
	include	"src/cube/light.s"	; light sourcing
	include	"src/cube/lines.s"	; hidden surfaces, clip and lines
	include	"src/cube/rubber.s"	; copy, rotate and the copperlist
	include	"src/cube/data.s"	; object and copperlist
