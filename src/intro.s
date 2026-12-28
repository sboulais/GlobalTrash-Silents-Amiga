*----------------------------------------------------------------------------
* intro.s - GLOBAL TRASH part 1: boot, loader and intro
* Cylinder 0-9 of the disk. Everything runs at the address it is loaded to,
* so disk offset 0 = $84. That is why the org looks so strange: the boot block
* just loads itself again together with the rest of the intro.
*
*   $00084  boot block, trackloader, start up
*   $00472  noisetracker replay
*   $00c42  mod.intro(hunting)
*   $08dd6  the intro (runs in the interrupt while we are loading)
*   $090fe  copperlists and pictures
*   $19e86  mfm buffer (and ... see the note there!)
*----------------------------------------------------------------------------

	include	"src/hardware.i"

ExecBase	equ	$00004		; pointer to exec.library
Vec_Reset	equ	$00008		; the reset code is copied here
Vec_Reset2	equ	$0000c
Vec_Reset3	equ	$00010
MainPrg		equ	$24e2e		; long: start address of the main program
ClearMem	equ	$60000		; is cleared, good for clearing registers
LogoCopy	equ	$78000		; clean copy of the logo
ShineBuf	equ	$7c000		; the light, cut by the stencil
Stack		equ	$7ff00
KickReset	equ	$fc00d0		; RESET in kickstart 1.2/1.3
mfm_size	equ	$1600		; one track side = 11 sectors
n_note		equ	0		; note and command from the pattern
n_cmd		equ	2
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
ac_len		equ	4		; audio channel registers
ac_per		equ	6
ac_vol		equ	8

	org	$84

	include	"src/intro/boot.s"	; the boot block
	include	"src/intro/loader.s"	; trackloader
	include	"src/intro/startup.s"	; take over the machine
	include	"src/intro/replay.s"	; noisetracker replay
	include	"src/intro/intro.s"	; the intro
	include	"src/intro/gfx.s"	; copperlists and pictures
