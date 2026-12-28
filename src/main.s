*----------------------------------------------------------------------------
* main.s - GLOBAL TRASH part 2: the main program
* Cylinder 10-34. The first long is the start address, the intro jumps there.
*
* Two smaller sources are assembled first and included as binaries,
* because they run at another address:
*   src/cube.s ($40000), src/tsl.s ($58000)
* and four are loaded while the demo is running, see LoadList:
*   src/vectors.s ($38000), src/picture.s ($58000), the spaceship ($40400)
*   and src/theend.s ($20000)
*----------------------------------------------------------------------------

	include	"src/hardware.i"

Vec_Reset	equ	$00008
ExcRTE		equ	$00014		; an rte for all the vectors we don't use
FirstVec	equ	$00018
LastVec		equ	$00084
MainStack	equ	$00280
ModAddr		equ	$00284		; the module lives down here
BobScr1		equ	$70d38
BobScr2		equ	$7649c
MFMBuf		equ	$78000
PlaScr		equ	$78d00		; 4 planes of 46*160
PlaPl1		equ	$78d2e
DotScr		equ	$7a400
PlaPl2		equ	$7a9ee
LogScrBuf	equ	$7b4b0
TextScr		equ	$7bc00		; 320x141x3, page of text
PlaPl3		equ	$7c6ae
LogScrBuf2	equ	$7cdae
ShipScr		equ	$7d300
PlaPl4		equ	$7e36e
TextScrEnd	equ	$7ff80
EndMem		equ	$80000
VectorPart	equ	$38000		; src/vectors.s
PicturePart	equ	$58000		; src/picture.s
TslPart		equ	$58000		; src/tsl.s
CubePart	equ	$40000		; src/cube.s
CubePartEnd	equ	$41b5c
EndPlane3	equ	Script+158*44	; THE END: planes 3-5, on top of old code
EndPlane4	equ	EndPlane3+96*44
EndPlane5	equ	EndPlane4+96*44
LastPart	equ	$3c000		; src/theend.s
ShipMasks	equ	$40400		; the spaceship animation
ShipData	equ	$41d50
DotPoints	equ	MusicMod	; the module is moved at start, so
PlasmaCop	equ	MusicMod	; ..this is free memory now
RotPoints	equ	MusicMod
BobPoints	equ	MusicMod
BobPoints2	equ	MusicMod+$180
PlasmaBars	equ	MusicMod+$72
RotTab		equ	MusicMod	; 512*64 words
RotTabMid	equ	RotTab+$8040
DivTab		equ	MusicMod+$10000
DotTab		equ	MusicMod+$be8	; 256*128 words
DotTabMid	equ	DotTab+$8080
DotCols		equ	DotTab+$10000
ac_len		equ	4
ac_per		equ	6
ac_vol		equ	8

	org	$24e2e

MainStart:					; the intro jumps here
	dc.l	Start
	dc.w	$0000
	include	"src/main/player.s"	; the music player
	include	"src/main/gfx1.s"	; pictures for the panel, fonts and sine
	include	"src/main/gfx2.s"	; sprites and small tables
	include	"src/main/start.s"	; start, interrupt and trackloader
	include	"src/main/scroller.s"	; scroll text and the panel
	include	"src/main/fades.s"	; colour fades
	include	"src/main/endpart.s"	; THE END and loading of the last part
	include	"src/main/script.s"	; the script
	include	"src/main/playerinit.s"	; start of the music
	include	"src/main/callparts.s"	; small parts and the titles
	include	"src/main/bobs.s"	; vector bobs and text
	include	"src/main/text.s"	; the text writer
	include	"src/main/dots.s"	; transparent sphere of 508 dots
	include	"src/main/ship.s"	; raytraced spaceship
	include	"src/main/plasma.s"	; rgb plasma
	include	"src/main/logo.s"	; rotating logos
	include	"src/main/data.s"	; objects, script and texts
	include	"src/main/gfx3.s"	; bobs, logos and titles
