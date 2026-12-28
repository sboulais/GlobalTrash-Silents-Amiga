*----------------------------------------------------------------------
* gfx3.s - bobs, logos and titles
*----------------------------------------------------------------------
BobGfx:
	incbin	"data/gfx/bobs.raw"		; 632 bytes
BobPal:
	dc.w	$00a7,$0084,$0052,$036d,$035a,$0237,$0225
BobMask:
	incbin	"data/gfx/bobs_mask.raw"	; 630 bytes
TslCode:					; src/tsl.s, moved to $58000
	incbin	"build/tsl.bin"			; 7974 bytes
Logo3Gfx:
	incbin	"data/gfx/logo3_176x88x3.raw"	; 5808 bytes
	dc.w	$0001
Logo3Pal:
	dc.w	$0efd,$0deb,$0bc9,$09a7,$0674,$0452,$0331
Logo2Gfx:
	incbin	"data/gfx/logo2_176x79x3.raw"	; 5214 bytes
	dc.w	$0001
Logo2Pal:
	dc.w	$0cef,$0ace,$08ac,$0579,$0357,$0246,$0135
Logo1Gfx:
	incbin	"data/gfx/logo1_176x92x3.raw"	; 6072 bytes
Logo1Pal:					; the right colours, but LogoPal1 is used
	dc.w	$0000,$0fdd,$0dab,$0b78,$0a57,$0836,$0725,$0604
CubeCode:					; src/cube.s, moved to $40000
	incbin	"build/cube.bin"		; 7002 bytes
TitleGfx1:
	incbin	"data/gfx/title_global_320x97x1.raw"	; 3880 bytes
TitleGfx2:
	incbin	"data/gfx/title_trash_320x97x1.raw"	; 3880 bytes
TitleGfx3:
	incbin	"data/gfx/title_by_320x194x1.raw"	; 7760 bytes
TitleGfx4:
	incbin	"data/gfx/title_silents_320x97x1.raw"	; 3880 bytes
MusicMod:					; 23 samples, 47 positions
	incbin	"data/music/main.noisepacker"	; 150442 bytes

*----------------------------------------------------------------------------
* The music ends here. The rest of the 25 cylinders is empty except for 3 bytes
* that lie 46 bytes apart: 3 lines from a screen of the vector part ($68000),
* that was still in the memory when the file was saved.
*----------------------------------------------------------------------------
Leftover:
	incbin	"data/leftovers/main_tail.bin"	; 11762 bytes
