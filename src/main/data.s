*----------------------------------------------------------------------
* data.s - objects, script and texts
*----------------------------------------------------------------------

*----------------------------------------------------------------------------
* Points: number-1, then x,y. Lines: 2 pointers to screen points, 0 = end.
*----------------------------------------------------------------------------
Logo1Pts:
	dc.w	$0049
	dc.w	-42,32,-60,18,-54,0,-54,14
	dc.w	-64,-20,-52,-4,-52,12,-46,-8
	dc.w	-50,16,-40,-16,-32,-16,-32,-12
	dc.w	-38,0,-32,16,-28,10,-28,-16
	dc.w	-18,-16,-16,-16,-12,-16,-24,16
	dc.w	-28,16,-22,16,-12,16,-12,-10
	dc.w	-10,16,2,16,2,-6,-2,0
	dc.w	-2,8,-2,-2,2,-8,-14,-20
	dc.w	14,-32,4,2,10,2,14,-14
	dc.w	18,2,24,2,24,4,18,4
	dc.w	14,20,10,4,4,4,14,38
	dc.w	26,16,26,-16,30,-16,30,-2
	dc.w	26,2,30,8,30,16,28,2
	dc.w	32,0,38,0,40,2,38,6
	dc.w	32,6,38,16,38,8,42,2
	dc.w	38,-2,38,-16,42,-16,42,16
	dc.w	44,10,44,-16,54,-16,56,-16
	dc.w	60,-16,48,16,44,16,50,16
	dc.w	60,16,60,-10
Logo1Lines:
	dc.l	LogoXY
	dc.l	LogoXY+4
	dc.l	LogoXY+4
	dc.l	LogoXY+8
	dc.l	LogoXY+8
	dc.l	LogoXY+12
	dc.l	LogoXY+12
	dc.l	LogoXY
	dc.l	LogoXY+16
	dc.l	LogoXY+20
	dc.l	LogoXY+20
	dc.l	LogoXY+24
	dc.l	LogoXY+24
	dc.l	LogoXY+28
	dc.l	LogoXY+28
	dc.l	LogoXY+16
	dc.l	LogoXY+32
	dc.l	LogoXY+36
	dc.l	LogoXY+36
	dc.l	LogoXY+40
	dc.l	LogoXY+40
	dc.l	LogoXY+32
	dc.l	LogoXY+44
	dc.l	LogoXY+48
	dc.l	LogoXY+48
	dc.l	LogoXY+52
	dc.l	LogoXY+52
	dc.l	LogoXY+44
	dc.l	LogoXY+56
	dc.l	LogoXY+60
	dc.l	LogoXY+60
	dc.l	LogoXY+64
	dc.l	LogoXY+64
	dc.l	LogoXY+56
	dc.l	LogoXY+68
	dc.l	LogoXY+72
	dc.l	LogoXY+72
	dc.l	LogoXY+76
	dc.l	LogoXY+76
	dc.l	LogoXY+80
	dc.l	LogoXY+80
	dc.l	LogoXY+68
	dc.l	LogoXY+84
	dc.l	LogoXY+88
	dc.l	LogoXY+88
	dc.l	LogoXY+92
	dc.l	LogoXY+92
	dc.l	LogoXY+84
	dc.l	LogoXY+96
	dc.l	LogoXY+100
	dc.l	LogoXY+100
	dc.l	LogoXY+104
	dc.l	LogoXY+104
	dc.l	LogoXY+108
	dc.l	LogoXY+108
	dc.l	LogoXY+112
	dc.l	LogoXY+112
	dc.l	LogoXY+96
	dc.l	LogoXY+116
	dc.l	LogoXY+120
	dc.l	LogoXY+120
	dc.l	LogoXY+124
	dc.l	LogoXY+124
	dc.l	LogoXY+116
	dc.l	LogoXY+128
	dc.l	LogoXY+132
	dc.l	LogoXY+132
	dc.l	LogoXY+136
	dc.l	LogoXY+136
	dc.l	LogoXY+140
	dc.l	LogoXY+140
	dc.l	LogoXY+144
	dc.l	LogoXY+144
	dc.l	LogoXY+148
	dc.l	LogoXY+148
	dc.l	LogoXY+128
	dc.l	LogoXY+152
	dc.l	LogoXY+156
	dc.l	LogoXY+156
	dc.l	LogoXY+160
	dc.l	LogoXY+160
	dc.l	LogoXY+164
	dc.l	LogoXY+164
	dc.l	LogoXY+168
	dc.l	LogoXY+168
	dc.l	LogoXY+172
	dc.l	LogoXY+172
	dc.l	LogoXY+152
	dc.l	LogoXY+176
	dc.l	LogoXY+180
	dc.l	LogoXY+180
	dc.l	LogoXY+184
	dc.l	LogoXY+184
	dc.l	LogoXY+188
	dc.l	LogoXY+188
	dc.l	LogoXY+192
	dc.l	LogoXY+192
	dc.l	LogoXY+196
	dc.l	LogoXY+196
	dc.l	LogoXY+200
	dc.l	LogoXY+200
	dc.l	LogoXY+176
	dc.l	LogoXY+204
	dc.l	LogoXY+208
	dc.l	LogoXY+208
	dc.l	LogoXY+212
	dc.l	LogoXY+212
	dc.l	LogoXY+216
	dc.l	LogoXY+216
	dc.l	LogoXY+220
	dc.l	LogoXY+220
	dc.l	LogoXY+224
	dc.l	LogoXY+224
	dc.l	LogoXY+204
	dc.l	LogoXY+228
	dc.l	LogoXY+232
	dc.l	LogoXY+232
	dc.l	LogoXY+236
	dc.l	LogoXY+236
	dc.l	LogoXY+240
	dc.l	LogoXY+240
	dc.l	LogoXY+244
	dc.l	LogoXY+244
	dc.l	LogoXY+248
	dc.l	LogoXY+248
	dc.l	LogoXY+252
	dc.l	LogoXY+252
	dc.l	LogoXY+228
	dc.l	LogoXY+256
	dc.l	LogoXY+260
	dc.l	LogoXY+260
	dc.l	LogoXY+264
	dc.l	LogoXY+264
	dc.l	LogoXY+256
	dc.l	LogoXY+268
	dc.l	LogoXY+272
	dc.l	LogoXY+272
	dc.l	LogoXY+276
	dc.l	LogoXY+276
	dc.l	LogoXY+280
	dc.l	LogoXY+280
	dc.l	LogoXY+268
	dc.l	LogoXY+284
	dc.l	LogoXY+288
	dc.l	LogoXY+288
	dc.l	LogoXY+292
	dc.l	LogoXY+292
	dc.l	LogoXY+284
	dc.l	$00000000
Logo2Pts:
	dc.w	$005b
	dc.w	-64,2,-58,2,-54,12,-52,8
	dc.w	-48,16,-54,28,-40,28,-52,2
	dc.w	-46,2,-40,12,-36,2,-30,2
	dc.w	-30,28,-22,20,-22,2,-20,2
	dc.w	-20,28,-12,28,-12,24,-16,16
	dc.w	-12,6,-12,2,-8,2,-14,16
	dc.w	-8,28,0,28,-8,16,0,2
	dc.w	6,2,10,12,14,2,20,2
	dc.w	10,28,20,28,32,16,22,2
	dc.w	38,2,38,8,30,8,30,22
	dc.w	38,22,38,28,22,28,40,28
	dc.w	40,2,62,2,56,8,48,8
	dc.w	48,20,-56,0,-46,0,-40,-6
	dc.w	-40,-12,-36,-18,-36,-24,-40,-28
	dc.w	-56,-28,-56,-22,-50,-22,-46,-18
	dc.w	-46,-12,-50,-8,-56,-8,-34,-28
	dc.w	-28,-28,-24,-16,-20,-28,-14,-28
	dc.w	-24,0,-14,0,-14,-28,8,-28
	dc.w	2,-20,-6,-20,-6,-10,8,0
	dc.w	8,-28,30,-28,24,-20,16,-20
	dc.w	16,-10,30,-28,30,0,42,-14
	dc.w	32,-28,48,-28,48,-20,40,-20
	dc.w	40,-8,48,-8,48,0,32,0
Logo2Lines:
	dc.l	LogoXY
	dc.l	LogoXY+4
	dc.l	LogoXY+4
	dc.l	LogoXY+8
	dc.l	LogoXY+8
	dc.l	LogoXY+12
	dc.l	LogoXY+12
	dc.l	LogoXY+16
	dc.l	LogoXY+16
	dc.l	LogoXY+20
	dc.l	LogoXY+20
	dc.l	LogoXY
	dc.l	LogoXY+24
	dc.l	LogoXY+28
	dc.l	LogoXY+28
	dc.l	LogoXY+32
	dc.l	LogoXY+32
	dc.l	LogoXY+36
	dc.l	LogoXY+36
	dc.l	LogoXY+40
	dc.l	LogoXY+40
	dc.l	LogoXY+44
	dc.l	LogoXY+44
	dc.l	LogoXY+24
	dc.l	LogoXY+44
	dc.l	LogoXY+48
	dc.l	LogoXY+48
	dc.l	LogoXY+52
	dc.l	LogoXY+52
	dc.l	LogoXY+56
	dc.l	LogoXY+56
	dc.l	LogoXY+44
	dc.l	LogoXY+60
	dc.l	LogoXY+64
	dc.l	LogoXY+64
	dc.l	LogoXY+68
	dc.l	LogoXY+68
	dc.l	LogoXY+72
	dc.l	LogoXY+72
	dc.l	LogoXY+76
	dc.l	LogoXY+76
	dc.l	LogoXY+80
	dc.l	LogoXY+80
	dc.l	LogoXY+84
	dc.l	LogoXY+84
	dc.l	LogoXY+60
	dc.l	LogoXY+88
	dc.l	LogoXY+92
	dc.l	LogoXY+92
	dc.l	LogoXY+96
	dc.l	LogoXY+96
	dc.l	LogoXY+100
	dc.l	LogoXY+100
	dc.l	LogoXY+104
	dc.l	LogoXY+104
	dc.l	LogoXY+108
	dc.l	LogoXY+108
	dc.l	LogoXY+88
	dc.l	LogoXY+108
	dc.l	LogoXY+112
	dc.l	LogoXY+112
	dc.l	LogoXY+116
	dc.l	LogoXY+116
	dc.l	LogoXY+120
	dc.l	LogoXY+120
	dc.l	LogoXY+124
	dc.l	LogoXY+124
	dc.l	LogoXY+128
	dc.l	LogoXY+128
	dc.l	LogoXY+108
	dc.l	LogoXY+124
	dc.l	LogoXY+132
	dc.l	LogoXY+132
	dc.l	LogoXY+136
	dc.l	LogoXY+136
	dc.l	LogoXY+124
	dc.l	LogoXY+140
	dc.l	LogoXY+144
	dc.l	LogoXY+144
	dc.l	LogoXY+148
	dc.l	LogoXY+148
	dc.l	LogoXY+152
	dc.l	LogoXY+152
	dc.l	LogoXY+140
	dc.l	LogoXY+156
	dc.l	LogoXY+160
	dc.l	LogoXY+160
	dc.l	LogoXY+164
	dc.l	LogoXY+164
	dc.l	LogoXY+168
	dc.l	LogoXY+168
	dc.l	LogoXY+156
	dc.l	LogoXY+172
	dc.l	LogoXY+176
	dc.l	LogoXY+176
	dc.l	LogoXY+180
	dc.l	LogoXY+180
	dc.l	LogoXY+184
	dc.l	LogoXY+184
	dc.l	LogoXY+188
	dc.l	LogoXY+188
	dc.l	LogoXY+192
	dc.l	LogoXY+192
	dc.l	LogoXY+172
	dc.l	LogoXY+196
	dc.l	LogoXY+200
	dc.l	LogoXY+200
	dc.l	LogoXY+204
	dc.l	LogoXY+204
	dc.l	LogoXY+208
	dc.l	LogoXY+208
	dc.l	LogoXY+212
	dc.l	LogoXY+212
	dc.l	LogoXY+216
	dc.l	LogoXY+216
	dc.l	LogoXY+220
	dc.l	LogoXY+220
	dc.l	LogoXY+224
	dc.l	LogoXY+224
	dc.l	LogoXY+228
	dc.l	LogoXY+228
	dc.l	LogoXY+232
	dc.l	LogoXY+232
	dc.l	LogoXY+236
	dc.l	LogoXY+236
	dc.l	LogoXY+240
	dc.l	LogoXY+240
	dc.l	LogoXY+244
	dc.l	LogoXY+244
	dc.l	LogoXY+248
	dc.l	LogoXY+248
	dc.l	LogoXY+196
	dc.l	LogoXY+252
	dc.l	LogoXY+256
	dc.l	LogoXY+256
	dc.l	LogoXY+260
	dc.l	LogoXY+260
	dc.l	LogoXY+264
	dc.l	LogoXY+264
	dc.l	LogoXY+268
	dc.l	LogoXY+268
	dc.l	LogoXY+272
	dc.l	LogoXY+272
	dc.l	LogoXY+252
	dc.l	LogoXY+276
	dc.l	LogoXY+280
	dc.l	LogoXY+280
	dc.l	LogoXY+284
	dc.l	LogoXY+284
	dc.l	LogoXY+288
	dc.l	LogoXY+288
	dc.l	LogoXY+292
	dc.l	LogoXY+292
	dc.l	LogoXY+296
	dc.l	LogoXY+296
	dc.l	LogoXY+276
	dc.l	LogoXY+300
	dc.l	LogoXY+304
	dc.l	LogoXY+304
	dc.l	LogoXY+308
	dc.l	LogoXY+308
	dc.l	LogoXY+312
	dc.l	LogoXY+312
	dc.l	LogoXY+316
	dc.l	LogoXY+316
	dc.l	LogoXY+320
	dc.l	LogoXY+320
	dc.l	LogoXY+300
	dc.l	LogoXY+324
	dc.l	LogoXY+328
	dc.l	LogoXY+328
	dc.l	LogoXY+332
	dc.l	LogoXY+332
	dc.l	LogoXY+324
	dc.l	LogoXY+336
	dc.l	LogoXY+340
	dc.l	LogoXY+340
	dc.l	LogoXY+344
	dc.l	LogoXY+344
	dc.l	LogoXY+348
	dc.l	LogoXY+348
	dc.l	LogoXY+336
	dc.l	LogoXY+352
	dc.l	LogoXY+356
	dc.l	LogoXY+356
	dc.l	LogoXY+360
	dc.l	LogoXY+360
	dc.l	LogoXY+364
	dc.l	LogoXY+364
	dc.l	LogoXY+352
	dc.l	$00000000
Logo3Pts:
	dc.w	$0048
	dc.w	-62,2,-62,12,-42,2,-50,10
	dc.w	-42,6,-42,16,-50,20,-42,20
	dc.w	-42,32,-62,32,-40,32,-22,32
	dc.w	-22,20,-28,16,-40,2,-22,12
	dc.w	-22,2,-20,32,-2,32,-2,20
	dc.w	-8,20,-2,2,-20,2,-20,12
	dc.w	-14,16,0,32,0,2,10,2
	dc.w	8,12,2,32,18,32,18,12
	dc.w	20,32,38,32,38,20,32,16
	dc.w	20,2,38,12,38,2,40,32
	dc.w	40,2,50,2,42,32,52,2
	dc.w	58,2,54,12,58,12,60,32
	dc.w	-36,0,-36,-32,-22,0,-20,0
	dc.w	-34,-32,-14,-32,-20,-14,-14,0
	dc.w	-12,0,-2,0,-2,-18,-8,-32
	dc.w	-2,-32,0,-32,0,0,12,0
	dc.w	14,0,14,-32,24,-32,16,0
	dc.w	26,-32,30,-32,36,-24,36,-6
	dc.w	30,0
Logo3Lines:
	dc.l	LogoXY
	dc.l	LogoXY+4
	dc.l	LogoXY+4
	dc.l	LogoXY+8
	dc.l	LogoXY+8
	dc.l	LogoXY
	dc.l	LogoXY+12
	dc.l	LogoXY+16
	dc.l	LogoXY+16
	dc.l	LogoXY+20
	dc.l	LogoXY+20
	dc.l	LogoXY+24
	dc.l	LogoXY+24
	dc.l	LogoXY+12
	dc.l	LogoXY+28
	dc.l	LogoXY+32
	dc.l	LogoXY+32
	dc.l	LogoXY+36
	dc.l	LogoXY+36
	dc.l	LogoXY+28
	dc.l	LogoXY+40
	dc.l	LogoXY+44
	dc.l	LogoXY+44
	dc.l	LogoXY+48
	dc.l	LogoXY+48
	dc.l	LogoXY+40
	dc.l	LogoXY+56
	dc.l	LogoXY+60
	dc.l	LogoXY+60
	dc.l	LogoXY+64
	dc.l	LogoXY+64
	dc.l	LogoXY+56
	dc.l	LogoXY+40
	dc.l	LogoXY+52
	dc.l	LogoXY+52
	dc.l	LogoXY+56
	dc.l	LogoXY+56
	dc.l	LogoXY+40
	dc.l	LogoXY+68
	dc.l	LogoXY+72
	dc.l	LogoXY+72
	dc.l	LogoXY+76
	dc.l	LogoXY+76
	dc.l	LogoXY+68
	dc.l	LogoXY+84
	dc.l	LogoXY+88
	dc.l	LogoXY+88
	dc.l	LogoXY+92
	dc.l	LogoXY+92
	dc.l	LogoXY+84
	dc.l	LogoXY+68
	dc.l	LogoXY+80
	dc.l	LogoXY+80
	dc.l	LogoXY+84
	dc.l	LogoXY+84
	dc.l	LogoXY+96
	dc.l	LogoXY+96
	dc.l	LogoXY+68
	dc.l	LogoXY+100
	dc.l	LogoXY+104
	dc.l	LogoXY+104
	dc.l	LogoXY+108
	dc.l	LogoXY+108
	dc.l	LogoXY+100
	dc.l	LogoXY+112
	dc.l	LogoXY+116
	dc.l	LogoXY+116
	dc.l	LogoXY+120
	dc.l	LogoXY+120
	dc.l	LogoXY+124
	dc.l	LogoXY+124
	dc.l	LogoXY+112
	dc.l	LogoXY+128
	dc.l	LogoXY+132
	dc.l	LogoXY+132
	dc.l	LogoXY+136
	dc.l	LogoXY+136
	dc.l	LogoXY+128
	dc.l	LogoXY+144
	dc.l	LogoXY+148
	dc.l	LogoXY+148
	dc.l	LogoXY+152
	dc.l	LogoXY+152
	dc.l	LogoXY+144
	dc.l	LogoXY+128
	dc.l	LogoXY+140
	dc.l	LogoXY+140
	dc.l	LogoXY+144
	dc.l	LogoXY+144
	dc.l	LogoXY+128
	dc.l	LogoXY+156
	dc.l	LogoXY+160
	dc.l	LogoXY+160
	dc.l	LogoXY+164
	dc.l	LogoXY+164
	dc.l	LogoXY+156
	dc.l	LogoXY+168
	dc.l	LogoXY+172
	dc.l	LogoXY+172
	dc.l	LogoXY+176
	dc.l	LogoXY+176
	dc.l	LogoXY+180
	dc.l	LogoXY+180
	dc.l	LogoXY+184
	dc.l	LogoXY+184
	dc.l	LogoXY+188
	dc.l	LogoXY+188
	dc.l	LogoXY+168
	dc.l	LogoXY+192
	dc.l	LogoXY+196
	dc.l	LogoXY+196
	dc.l	LogoXY+200
	dc.l	LogoXY+200
	dc.l	LogoXY+192
	dc.l	LogoXY+204
	dc.l	LogoXY+208
	dc.l	LogoXY+208
	dc.l	LogoXY+212
	dc.l	LogoXY+212
	dc.l	LogoXY+216
	dc.l	LogoXY+216
	dc.l	LogoXY+220
	dc.l	LogoXY+220
	dc.l	LogoXY+204
	dc.l	LogoXY+224
	dc.l	LogoXY+228
	dc.l	LogoXY+228
	dc.l	LogoXY+232
	dc.l	LogoXY+232
	dc.l	LogoXY+236
	dc.l	LogoXY+236
	dc.l	LogoXY+240
	dc.l	LogoXY+240
	dc.l	LogoXY+232
	dc.l	LogoXY+232
	dc.l	LogoXY+224
	dc.l	LogoXY+244
	dc.l	LogoXY+248
	dc.l	LogoXY+248
	dc.l	LogoXY+252
	dc.l	LogoXY+252
	dc.l	LogoXY+244
	dc.l	LogoXY+256
	dc.l	LogoXY+260
	dc.l	LogoXY+260
	dc.l	LogoXY+264
	dc.l	LogoXY+264
	dc.l	LogoXY+256
	dc.l	LogoXY+268
	dc.l	LogoXY+272
	dc.l	LogoXY+272
	dc.l	LogoXY+276
	dc.l	LogoXY+276
	dc.l	LogoXY+280
	dc.l	LogoXY+280
	dc.l	LogoXY+284
	dc.l	LogoXY+284
	dc.l	LogoXY+288
	dc.l	LogoXY+288
	dc.l	LogoXY+268
	dc.l	$00000000

*----------------------------------------------------------------------------
* THE SCRIPT. The whole demo is here.
*----------------------------------------------------------------------------
ScriptData:					; next colours for the bars
	dc.b	$03
	dc.b	$01,$00,$20			; wait 32 frames
	dc.b	$ff				; stop the fade
	dc.b	$07				; bobs and a page of text
	dc.b	$08				; text
	dc.b	$0b				; logo
	dc.b	$08				; text
	dc.b	$0b				; logo
	dc.b	$08				; text
	dc.b	$0b				; logo
	dc.b	$02				; panel in
	dc.b	$01,$00,$20			; wait 32 frames
	dc.b	$ff				; stop the fade
	dc.b	$0e				; text, and load the next file
	dc.b	$64				; vectors, next scene
	dc.b	$0e				; text, and load the next file
	dc.b	$80				; panel out
	dc.b	$01,$00,$20			; wait 32 frames
	dc.b	$ff				; stop the fade
	dc.b	$36				; the picture
	dc.b	$81				; panel in
	dc.b	$01,$00,$20			; wait 32 frames
	dc.b	$ff				; stop the fade
	dc.b	$08				; text
	dc.b	$05				; transparent sphere
	dc.b	$0e				; text, and load the next file
	dc.b	$06				; spaceship
	dc.b	$07				; bobs and a page of text
	dc.b	$08				; text
	dc.b	$0c				; plasma
	dc.b	$08				; text
	dc.b	$80				; panel out
	dc.b	$01,$00,$20			; wait 32 frames
	dc.b	$ff				; stop the fade
	dc.b	$10				; tsl logo
	dc.b	$81				; panel in
	dc.b	$01,$00,$20			; wait 32 frames
	dc.b	$ff				; stop the fade
	dc.b	$08				; text
	dc.b	$64				; vectors, next scene
	dc.b	$08				; text
	dc.b	$0a				; THE END
ScriptEnd:					; wait 40 frames
	dc.b	$01,$00,$28
	dc.b	$00
ScriptPtr:
	dc.l	ScriptData

*----------------------------------------------------------------------------
* 4 palettes for the text, 7 colours each
*----------------------------------------------------------------------------
TextPals:
	dc.w	$0cde,$09bb,$08aa,$0577,$0466,$0355,$0244
	dc.w	$0ddf,$0bad,$097a,$0758,$0645,$0422,$0300
	dc.w	$0ffb,$0dd8,$0cc7,$0996,$0774,$0553,$0442
	dc.w	$07df,$06bd,$05ac,$048a,$0368,$0257,$0145
TextPalPtr:
	dc.l	TextPalList
TextPalList:					; which palette for the pages, offset
	dc.w	$002a
	dc.w	$0000
	dc.w	$0000
	dc.w	$0000
	dc.w	$002a
	dc.w	$002a
	dc.w	$0000
	dc.w	$0000
	dc.w	$000e
	dc.w	$000e
	dc.w	$0000
	dc.w	$001c
	dc.w	$001c

*----------------------------------------------------------------------------
* The pages. $02 = new line, $01 = empty line. Every page has 8 lines.
*----------------------------------------------------------------------------
TextPages:
	dc.b	$01,$02,"     silents dk     ",$01,$02
	dc.b	"  proudly presents  ",$01,$01,$02
	dc.b	"    global trash    ",$01,$01,$01,$01,$01,$01,$02
	dc.b	"     coding by      ",$01,$01,$01,$01,$01,$01,$01,$01,$02
	dc.b	"    graphics by     ",$01,$01,$01,$01,$01,$01,$01,$01,$02
	dc.b	"      music by      ",$01,$01,$01,$01,$01,$01,$01,$02
	dc.b	"lets start the demo ",$02
	dc.b	"  with an advanced  ",$02
	dc.b	"   vector routine   ",$01,$01,$01,$01,$01,$02
	dc.b	"      and now       ",$02
	dc.b	"    a picture by    ",$01,$02
	dc.b	"   our new gfx-man  ",$02
	dc.b	"       sionic       ",$01,$01,$02
	dc.b	"    here we have    ",$02
	dc.b	"a transparent sphere",$01,$02
	dc.b	"508 zooming vecplots",$01,$02
	dc.b	" no mirror cheating ",$02
	dc.b	"or fake calculations",$02
	dc.b	"this is real vector ",$02
	dc.b	"    calculation!    ",$01,$01,$01,$02
	dc.b	" time for a little  ",$02
	dc.b	"spaceship animation ",$01,$02
	dc.b	"raytraced, ofcourse!",$01,$01,$01,$02
	dc.b	"   this demo was    ",$02
	dc.b	"  released at the   ",$01,$02
	dc.b	"    static bytes    ",$02
	dc.b	"        and         ",$02
	dc.b	"      prologic      ",$02
	dc.b	"       party        ",$01,$01,$01,$01,$02
	dc.b	" have you ever seen ",$01,$02
	dc.b	" 1 pixel rgb plasma?",$01,$01,$01,$01,$01,$01,$02
	dc.b	"   coming up is a   ",$01,$02
	dc.b	"      tsl logo      ",$01,$01,$01,$01,$02
	dc.b	"and let us show you ",$02
	dc.b	"  the last object   ",$02
	dc.b	"  from our vector   ",$02
	dc.b	"      routine.      ",$01,$01,$02
	dc.b	" flying like hell!! ",$01,$01,$01,$01,$02
	dc.b	" the memory is now  ",$02
	dc.b	" empty, so we have  ",$02
	dc.b	"     to load...     ",$01,$01,$01
	dc.b	" ",$00
	dc.b	$00,$00,$00
TextPal5:					; not used
	dc.w	$0bbd,$099b,$088a,$0668,$0557,$0446,$0335
TextFont:					; 48 letters 16x15
	incbin	"data/gfx/textfont_768x15x3.raw"	; 4320 bytes
WipeGfx:					; 3 frames, mixed
	incbin	"data/gfx/wipe_304x16x2_ni.raw"	; 1216 bytes
