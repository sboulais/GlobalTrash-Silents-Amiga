*----------------------------------------------------------------------------
* picture.s - GLOBAL TRASH: the picture by Sionic
* The big GLOBAL TRASH picture by Sionic: 368x290 (overscan), 32 colours.
* Loaded from cylinder 38-43 to $58000.
*
* It fades in from the top with 16 steps, and every second line has its own 32
* colours in the copperlist. Only a window of 16 lines moves down
* through the list, so 512 colours are enough for each frame.
*----------------------------------------------------------------------------

	include	"src/hardware.i"

PicList		equ	$686e0		; the real copperlist, after the picture
FADESTEP	equ	4+32*4		; one line in the copperlist

	org	$58000

	include	"src/picture/main.s"	; fade in, fade out
