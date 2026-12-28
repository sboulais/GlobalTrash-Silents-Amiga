*----------------------------------------------------------------------
* boot.s - the boot block
*----------------------------------------------------------------------

*----------------------------------------------------------------------------
* Kickstart loads these 1024 bytes anywhere it likes and jumps to BootCode.
* We move the loader to $104 and forget all about dos.
*----------------------------------------------------------------------------
BootBlock:
	dc.b	"DOS",0
	dc.l	$2a85740c			; boot checksum
	dc.l	$000006ca			; should be 880. nobody cares

BootCode:
	lea	LoadNext(pc),a0			; pc relative: we don't know where we are
	lea	LoadNext,a1			; ..but this is where we want to be
	move.w	#255,d7
.loop
	move.l	(a0)+,(a1)+
	dbf	d7,.loop
	jmp	Start
BootText:					; hej lamer
	dc.b	"What the hell are you doing in my boot? Get out of here "
	dc.b	"before I destroy your diskdrive! >"
