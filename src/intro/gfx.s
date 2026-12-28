*----------------------------------------------------------------------
* gfx.s - copperlists and pictures
*----------------------------------------------------------------------
TextCop:
	dc.w	SPR0PTH,$0000
	dc.w	SPR0PTL,$0000
	dc.w	SPR1PTH,$0000
	dc.w	SPR1PTL,$0000
	dc.w	SPR2PTH,$0000
	dc.w	SPR2PTL,$0000
	dc.w	SPR3PTH,$0000
	dc.w	SPR3PTL,$0000
	dc.w	SPR4PTH,$0000
	dc.w	SPR4PTL,$0000
	dc.w	SPR5PTH,$0000
	dc.w	SPR5PTL,$0000
	dc.w	SPR6PTH,$0000
	dc.w	SPR6PTL,$0000
	dc.w	SPR7PTH,$0000
	dc.w	SPR7PTL,$0000
	dc.w	DIWSTRT,$5781
	dc.w	DIWSTOP,$02c1
	dc.w	DDFSTRT,$0038
	dc.w	DDFSTOP,$00d0
	dc.w	BPLCON0,$2200			; 2 bitplanes
	dc.w	BPLCON1,$0000
	dc.w	BPLCON2,$0000
	dc.w	BPL1MOD,$0028
	dc.w	BPL2MOD,$0028
	dc.w	COLOR00
TextCopCols:
	dc.w	$0000
	dc.w	COLOR01,$0000
	dc.w	COLOR02,$0000
	dc.w	COLOR03,$0000
	dc.w	BPL1PTH,TextGfx>>16,BPL1PTL,TextGfx&$ffff
	dc.w	BPL2PTH,(TextGfx+40)>>16,BPL2PTL,(TextGfx+40)&$ffff
	dc.w	$ffff,$fffe			; end of list
TextPal:
	dc.w	$0000,$0cde,$09ab,$0567
TextGfx:
	incbin	"data/gfx/intro_text_320x171x2.raw"	; 13680 bytes
PicCop:
	dc.w	SPR0PTH,$0000
	dc.w	SPR0PTL,$0000
	dc.w	SPR1PTH,$0000
	dc.w	SPR1PTL,$0000
	dc.w	SPR2PTH,$0000
	dc.w	SPR2PTL,$0000
	dc.w	SPR3PTH,$0000
	dc.w	SPR3PTL,$0000
	dc.w	SPR4PTH,$0000
	dc.w	SPR4PTL,$0000
	dc.w	SPR5PTH,$0000
	dc.w	SPR5PTL,$0000
	dc.w	SPR6PTH,$0000
	dc.w	SPR6PTL,$0000
	dc.w	SPR7PTH,$0000
	dc.w	SPR7PTL,$0000
	dc.w	DIWSTRT,$2c81
	dc.w	DIWSTOP,$2cc1
	dc.w	DDFSTRT,$0038
	dc.w	DDFSTOP,$00d0
	dc.w	BPLCON0,$5200			; 5 bitplanes
	dc.w	BPLCON1,$0000
	dc.w	BPLCON2,$0000
	dc.w	BPL1MOD,$00a0
	dc.w	BPL2MOD,$00a0
	dc.w	COLOR00
PicCopCols:
	dc.w	$0000
	dc.w	COLOR01,$0000
	dc.w	COLOR02,$0000
	dc.w	COLOR03,$0000
	dc.w	COLOR04,$0000
	dc.w	COLOR05,$0000
	dc.w	COLOR06,$0000
	dc.w	COLOR07,$0000
	dc.w	COLOR08,$0000
	dc.w	COLOR09,$0000
	dc.w	COLOR10,$0000
	dc.w	COLOR11,$0000
	dc.w	COLOR12,$0000
	dc.w	COLOR13,$0000
	dc.w	COLOR14,$0000
	dc.w	COLOR15,$0000
	dc.w	COLOR16,$0000
	dc.w	COLOR17,$0000
	dc.w	COLOR18,$0000
	dc.w	COLOR19,$0000
	dc.w	COLOR20,$0000
	dc.w	COLOR21,$0000
	dc.w	COLOR22,$0000
	dc.w	COLOR23,$0000
	dc.w	COLOR24,$0000
	dc.w	COLOR25,$0000
	dc.w	COLOR26,$0000
	dc.w	COLOR27,$0000
	dc.w	COLOR28,$0000
	dc.w	COLOR29,$0000
	dc.w	COLOR30,$0000
	dc.w	COLOR31,$0000
	dc.w	BPL1PTH,PicGfx>>16,BPL1PTL,PicGfx&$ffff
	dc.w	BPL2PTH,(PicGfx+40)>>16,BPL2PTL,(PicGfx+40)&$ffff
	dc.w	BPL3PTH,(PicGfx+80)>>16,BPL3PTL,(PicGfx+80)&$ffff
	dc.w	BPL4PTH,(PicGfx+120)>>16,BPL4PTL,(PicGfx+120)&$ffff
	dc.w	BPL5PTH,(PicGfx+160)>>16,BPL5PTL,(PicGfx+160)&$ffff
	dc.w	$ffff,$fffe			; end of list
PicPal:
	dc.w	$0000,$0ffa,$0fe9,$0fc8,$0ea7,$0c86,$0b76,$0a65
	dc.w	$0955,$0844,$0734,$0533,$0422,$0fc5,$0c84,$07a7
	dc.w	$0465,$0444,$0656,$0545,$0434,$0323,$0223,$0334
	dc.w	$0445,$0556,$0667,$0889,$0aab,$0ccd,$0dde,$0fff
PicGfx:
	incbin	"data/gfx/intro_picture_320x256x5.raw"	; 51200 bytes
LogoStencil:					; where the light is not allowed
	incbin	"data/gfx/intro_logostencil_320x14x5.raw"	; 2800 bytes
ShineMask:
	incbin	"data/gfx/intro_shinemask_48x14x5.raw"	; 420 bytes
ShineGfx:
	incbin	"data/gfx/intro_shine_48x14x5.raw"	; 420 bytes

*----------------------------------------------------------------------------
* The rest of cylinder 9 is loaded, too, but never used. We read the disk
* to this place (and so it destroys itself while it is loading).
*----------------------------------------------------------------------------
MFMBuf:						; leftovers
	incbin	"data/leftovers/intro_tail.bin"	; 6654 bytes
