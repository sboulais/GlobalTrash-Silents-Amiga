*----------------------------------------------------------------------------
* theend.s - GLOBAL TRASH: the end
* The end. Loaded from cylinder 51-71 to $3c000 and started there. It moves
* itself down to $20000 and needs nothing from the main program any more:
*  1. the text "and finally..." while the pictures are unpacked
*  2. raytraced balls: 9 pictures with 320x149 dots and 32 colours, 25 frames a
*     second, 143 kb packed -> 290 kb
*  3. credits, 200 stars and a new song
*  4. jmp $8 = reset
*----------------------------------------------------------------------------

	include	"src/hardware.i"

Vec_Reset	equ	$00008
Vec_Level3	equ	$0006c
StarBuf1	equ	$186d6		; list of all dots we have plotted
StarBuf1End	equ	$189f6
StarBuf2	equ	$189fa
StarPoints	equ	$18d1e		; 200 stars, x,y,z.w
StarY		equ	$191ce		; y*126, and 0 = outside the screen
StarYMid	equ	$193de
StarZ		equ	$195ce		; 1/z
PackBits	equ	$28000		; only for the packer
PackBytes	equ	$30d70
PackSrc		equ	$39000		; 32 colours, 2 still pictures and the animation
Anim		equ	$3e3d8		; first of the 9 pictures
StarClr		equ	$60000
StarScr1	equ	$60000		; 336x256x3
StarScr2	equ	$68000
TextScr		equ	$70000		; 320x256x2
TextScr2	equ	$70f00		; first text line
UnpEnd		equ	$7fb80
mt_track	equ	28
ac_len		equ	4		; audio channel registers
ac_per		equ	6
ac_vol		equ	8
n_cmd		equ	2		; note and command from the pattern
n_cmdlo		equ	3
n_start		equ	4
n_length	equ	8
n_loopstart	equ	$a
n_replen	equ	$e
n_period	equ	$10
n_volume	equ	$13
n_toneportdir	equ	$14
n_toneportspd	equ	$15
n_wantedper	equ	$16
n_vibcmd	equ	$18
n_vibpos	equ	$19
n_dmabit	equ	$1a
ANIMPL		equ	40*149		; one bitplane
ANIMPIC		equ	ANIMPL*5
LISTEND		equ	-1

	org	$20000

	include	"src/theend/main.s"	; start and "and finally..."
	include	"src/theend/balls.s"	; raytraced balls
	include	"src/theend/credits.s"	; credits and stars
	include	"src/theend/text.s"	; the text
	include	"src/theend/credcop.s"	; copperlist
	include	"src/theend/replay.s"	; noisetracker replay
	include	"src/theend/data.s"	; song and pictures
