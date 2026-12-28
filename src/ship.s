*----------------------------------------------------------------------------
* ship.s - GLOBAL TRASH: the raytraced spaceship
* The raytraced spaceship. Loaded from cylinder 44-50 to $40400 while the dots
* are running. There is no code in here, src/main/ship.s unpacks it.
*
* 36 pictures, 192x60 dots, 4 bitplanes: 5760 bytes each, 207360 bytes. But most
* of the screen is empty, so it is only 70 kb packed.
*----------------------------------------------------------------------------


	org	$40400

	include	"src/ship/data.s"	; animation
