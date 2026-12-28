*----------------------------------------------------------------------------
* vectors.s - GLOBAL TRASH: vector engine
* Loaded from cylinder 35-37 to $38000 and called two times by the main program.
* Each time it runs one scene from the scripts in VecScripts:
*   scene 1: a floppy disk (look at the shutter!), a plane with hot engines and
*            a tube that changes its shape
*   scene 2: the big spaceship with blinking lights, "the last object from our
*            vector routine"
*
* What it can do:
*  - filled polygons, hidden surfaces, 7 colours
*  - lines and circles in the same object. A circle is a polygon with 16
*    points, made from the angles of its own axis
*  - surfaces are sorted (bubble sort) by the z of their middle point
*  - every group of polygons is drawn on its own work screen, filled by the
*    blitter and copied to the screen with a mask
*  - lines on the work screen are stored and drawn once more to remove them:
*    much faster than clearing
*----------------------------------------------------------------------------

	include	"src/hardware.i"

WorkScr		equ	$60000		; 3 planes, outlines
FillScr		equ	$68000		; 3 planes filled + 1 for the mask
FillMask	equ	$6d5b6
ClrScr		equ	$70000		; screens: $70000 and $78000, 3 planes
PLANE		equ	46*159		; bytes in one plane

	org	$38000

	include	"src/vectors/main.s"	; main loop and scenes
	include	"src/vectors/draw.s"	; rotate, sort and draw
	include	"src/vectors/data1.s"	; copperlist and interrupt
	include	"src/vectors/scenes.s"	; the scenes
	include	"src/vectors/objects.s"	; the objects
	include	"src/vectors/buffers.s"	; buffers
