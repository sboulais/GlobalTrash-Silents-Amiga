*----------------------------------------------------------------------
* gfx1.s - pictures for the panel, fonts and sine
*----------------------------------------------------------------------
TheEndGfx:
	incbin	"data/gfx/theend_96x96x3_ni.raw"	; 3456 bytes
TheEndPal:					; the real one is in BandCols
	dc.w	$0000,$0eef,$0bbc,$0889,$0667,$0445,$0558,$066a
BandGfx:					; one line for each angle
	incbin	"data/gfx/end_band_352x128x1.raw"	; 5632 bytes
PanelGfx:
	incbin	"data/gfx/panel_352x64x5_ni.raw"	; 14080 bytes
Font:						; 48 letters, 16x15
	incbin	"data/gfx/scrollfont_768x15x1.raw"	; 1440 bytes
Cosine:						; 4096 words, $4000 = 1.0
	incbin	"data/tables/cosine_4096w.bin"	; 8192 bytes
ScrollText:
	dc.b	"surprise surprise, silents dk are back after 4 months of har"
	dc.b	"d work. this demo was released at the static bytes and prolo"
	dc.b	"gic party, sorry summit on the 28. april. our new coder sunj"
	dc.b	"ohn has done all coding and mikael balle and me, jesper kyd,"
	dc.b	" have done most of the gfx, objects, music, designing and so"
	dc.b	" on. at the moment we are sitting at the summit? and the tim"
	dc.b	"e is 1 am. not very late i guess, but if you havent been sle"
	dc.b	"eping for a couple of days you are very tired. I would like "
	dc.b	"to greet some of my good friends here at this this party. hi"
	dc.b	" to the moses team-bender and u-matic, always remember lasse"
	dc.b	"s venner, crionics-i think we had a rather funny ride in the"
	dc.b	" van, to bad about the black kaffa tune he he. I would also "
	dc.b	"like to welcome our 2 new swedish swappers myfo and lando, i"
	dc.b	" hope you like our crazy group. Eh, fast normal personal gre"
	dc.b	"ets to Flash Production, robbisoft, arcane, extasy, share an"
	dc.b	"d enjoy, mahoney and kaktus, palace and brainstorm. Yo tsl s"
	dc.b	"weden, why arent you all here??? myfo and lando wishes to gr"
	dc.b	"eet the following groups... airwalk, amaze, artemis, action,"
	dc.b	" anarchy, blitz, cycron, cave, duel-crew, d-mob, defjam, equ"
	dc.b	"inox, fairlight, northstar, duplex, shadows, palace, vogue, "
	dc.b	"raf, rebels, wizzcat, pure metal coders, absehee, dazzle, pr"
	dc.b	"ologic, quartex, tetragon, utopia, no limits, euphoria, imp."
	dc.b	" 666, iris and endless piracy. see you in our next kyd-balle"
	dc.b	" production called a journey into the 25. century...        "
	dc.b	"         end of line... "
ScrollEnd:
	dc.b	" "
ScrollSpaces:
	dc.b	"  "
	ds.b	45
ScrollScr1:					; 44 bytes*16 lines, 2 of them
	ds.w	353
ScrollScr2:
	ds.w	353
