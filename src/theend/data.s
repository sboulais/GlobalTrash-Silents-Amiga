*----------------------------------------------------------------------
* data.s - song and pictures
*----------------------------------------------------------------------
mt_data:
	incbin	"data/music/mod.a.hiscore"	; 48546 bytes
	ds.w	4
AnimBits:					; 1 bit for each byte
	incbin	"data/anim/balls_bits.bin"	; 36208 bytes
AnimData:					; all bytes that are not zero
	incbin	"data/anim/balls_bytes.bin"	; 137986 bytes

*----------------------------------------------------------------------------
* The file is longer than it must be. This was in the memory: text from the main
* program, "the memory is now empty, so we have to load"...
*----------------------------------------------------------------------------
EndLeftover:
	incbin	"data/leftovers/theend_tail.bin"	; 1426 bytes
