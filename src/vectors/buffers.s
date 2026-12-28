*----------------------------------------------------------------------
* buffers.s - buffers
*----------------------------------------------------------------------
Mul46Neg:					; y*46 from line -79
	ds.w	79
Mul46:
	ds.w	280
CircleBuf:					; polygons made from the circles
	ds.w	4222
PointBuf:					; x,y on the screen
	ds.w	1024

*----------------------------------------------------------------------------
* The lists of lines grow downwards from OldList ($3efda) and NewList ($3e03a).
*----------------------------------------------------------------------------
SurfBuf:					; sorted: z.w, pointer.l
	ds.w	193

*----------------------------------------------------------------------------
* The file is saved with 3 whole cylinders. What we find here at the end is
* a piece of the raytraced balls from the last part. It was in the memory at
* the very same address ($3f95c-$40400).
*----------------------------------------------------------------------------
VecLeftover:
	incbin	"data/leftovers/vectors_tail.bin"	; 2724 bytes
