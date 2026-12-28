# Global Trash - The Silents DK, 1991

Commented 68000 source of the Amiga demo *Global Trash*, reconstructed from
the disk image. The sources assemble with **vasm in Devpac mode** and give back
a disk that is **byte for byte identical** to the original:

    6f471d757147f7926208c15bf2105c95f4e53af64c99e9e81e542c091c485533  (SHA-256)

Credits, as the demo gives them: code Sunjohn, graphics Mikael Balle, music
Jesper Kyd, full-screen logo Sionic; directed, produced, designed and developed
by Kyd-Balle Productions. Released at the Static Bytes and Prologic party.

> This is a reconstruction, not the original source. The instructions and the
> data are exactly those of the disk. The names, the comments and the split into
> files are ours, written in the style of the time. A joke in a comment is
> not a quote from the coder.

## Build

    python3 tools/build_globaltrash.py

It assembles the eight programs with `vasmm68k_mot -Fbin -devpac`, writes
`build/Silents-GlobalTrash.adf` and compares it with the original image. You need
Python 3 and `vasmm68k_mot` in the `PATH` (or in the variable `VASM`).

| Option | |
|---|---|
| `--previews` | also write the pictures as PNG in `build/preview/` |
| `--regenerate` | first write `src/` and `data/` again from the original disk and `tools/maps/`. **This overwrites changes made by hand in `src/`.** |

To assemble one program by hand, stay in the root directory:

    vasmm68k_mot -Fbin -devpac -o build/vectors.bin src/vectors.s

`src/main.s` includes `build/cube.bin` and `build/tsl.bin`, so `cube.s` and
`tsl.s` must be assembled first.

## The disk

There are no files and no directory: just programs, each starting on its own
cylinder (11264 bytes).

| Cylinder | Address | Source | What |
|---|---|---|---|
| 0-9 | `$84` | `src/intro.s` | boot block, loader, music, intro picture |
| 10-34 | `$24e2e` | `src/main.s` | the main program with most of the parts |
| 35-37 | `$38000` | `src/vectors.s` | vector engine |
| 38-43 | `$58000` | `src/picture.s` | the big picture |
| 44-50 | `$40400` | `src/ship.s` | raytraced spaceship (data only) |
| 51-71 | `$3c000`, moved to `$20000` | `src/theend.s` | raytraced balls and credits |
| 72-79 | never loaded | `data/leftovers/old_balls_cyl72.bin` | forgotten, see below |

`src/cube.s` (runs at `$40000`) and `src/tsl.s` (runs at `$58000`) are stored
inside the main program and copied to their address when it is their turn.

### Where to start reading

| File | |
|---|---|
| `src/intro/boot.s`, `startup.s` | boot block, taking over the machine |
| `src/intro/loader.s` | the trackloader |
| `src/main/data.s` (`ScriptData`) | the whole demo as a list of bytes |
| `src/main/script.s` | what the bytes mean |
| `src/main/scroller.s` | panel, scroller, and how the copper lists are linked |
| `src/main/dots.s`, `plasma.s`, `logo.s`, `bobs.s`, `endpart.s` | the effects |
| `src/vectors/draw.s` | rotate, sort, fill |

## How it works

### Boot and intro

1. The boot block copies the loader to low memory. It never returns to AmigaDOS.
2. All vectors are filled with an `rte`, and the 512 KB of memory are cleared by
   the blitter in four blits (the loader and the reset code stay).
3. The loader reads raw MFM with the disk DMA and decodes it with the CPU. The
   tracks are normal AmigaDOS tracks, so the disk can be copied with anything.
4. The music starts, then the pictures are loaded, then the main program. The
   intro runs in the vertical blank interrupt meanwhile. It looks at the
   number of the cylinder to know how far the loader is.
5. The first long word of the main program is its start address.

### The main program

The main loop does one thing: `Script` counts down a timer and then reads the next
byte of `ScriptData`. A byte is a command: a page of text, dots, plasma, load
the next file, and so on. A part runs until it is finished and returns.

The vertical blank interrupt does everything that must never stop: scroll text,
music, colour fades, and one routine that belongs to the current part
(`IrqJump`, an operand patched by the part).

The screen is made by **two copper lists that point at each other**. List 1
shows the panel, then changes `COP1LC` and jumps to list 2, which belongs to the
part. When list 2 is ready it jumps to `COP1LC`, which is now the second half of
list 1 with the scroll text. So a part only has to set `COP2LC`, and panel and
scroller stay on the screen whatever it does.

### The parts, in order

| Part | Source | Method |
|---|---|---|
| Titles | `main/callparts.s` | one bitplane and a flash |
| Rubber cube | `cube.s` | filled vectors with 57 old frames in a ring |
| Text pages, bobs | `main/text.s`, `bobs.s` | sprites wipe the letters in; 57 bobs with perspective |
| SUNJOHN / MIKAEL BALLE / JESPER KYD | `main/logo.s` | rotating filled outline, then the picture fades in |
| Floppy disk, plane, tube | `vectors.s`, scene 1 | filled vectors, 7 colours |
| Picture by Sionic | `picture.s` | 368x290 in 32 colours, faded in line by line |
| Transparent sphere | `main/dots.s` | 509 dots |
| Spaceship | `main/ship.s`, `ship.s` | 36 packed frames |
| RGB plasma | `main/plasma.s` | 1x1 pixels |
| TSL logo | `tsl.s` | filled vectors, 4 bitplanes, flashing colours |
| The last object | `vectors.s`, scene 2 | a big spaceship with circles and blinking lights |
| THE END | `main/endpart.s` | a waving road while the last file is loaded |
| Balls | `theend/balls.s` | 9 packed frames |
| Credits | `theend/credits.s`, `text.s` | 200 stars, new song |

At the end `jmp $8` resets the machine.

## Tricks

### System and loading

* **Reset from anywhere.** 12 bytes are copied to address `$8`. They call
  `Supervisor()` in exec with the reset code of the ROM, so `jmp $8` is a reset.
  The ROM address is `$fc00d0`, the one of Kickstart 1.2 and 1.3.
* **Music before its samples.** The song starts after the first load, while
  most of its samples are still on the disk. They arrive before they are needed.
* **Clearing registers from memory.** `movem.l` from an area full of zeros clears
  14 registers in one instruction. The demo does it before every call of the player.
* **Loading behind the show.** The next file is loaded during a page of
  text or during the waving road. The disk DMA and the interrupts do the work.
* **A program that moves itself.** The last part is loaded at `$3c000` and runs at
  `$20000`. Source and destination overlap, so the first loop copies the second
  loop and the program continues *in the copy* before the original is overwritten.
* **Free memory.** The module is moved to low memory at the start. The place where it
  was is then used for the tables of the dots, the logos and the plasma.

### Music

* The main song is a module packed with a NoisePacker-type packer. The loop
  points of the samples must be set a little *after* a note has started. Most
  players wait in a loop; this one uses two shots of a **CIA timer interrupt**.
* Note 0 means "no note", so entry 0 of the period table is never read. The coder
  put a **`bra` instruction** there: two bytes that are used after all.
* The intro and the credits use the NoiseTracker replay with a **master volume**.

### Copper and blitter

* **Rubber cube.** The cube itself is a normal vector cube. But the last 57 frames
  are kept, and on each of the 128 lines the copper sets new bitplane pointers.
  Two sines decide how *old* the frame on each line is. Every line shows
  another moment, and the turning cube bends like rubber. The light-sourced
  colours are kept in a ring of 57 as well, so they match.
* **Waving road.** Nothing is drawn. One picture holds a line for each width, and
  the copper chooses a line and new colours for every raster line. Far lines
  are overwritten by near ones in the list: hidden surfaces for free.
* **The copper starts the blitter.** In the dot part, the copper clears the old
  screen when the beam is below it.
* **Blitter interrupt.** In the logo part, one blit starts the next one, and the
  CPU doesn't wait.
* **Copy and fill in one blit.** All filled vectors copy the outline from a
  work screen to the visible screen descending, with exclusive fill. The outline
  is then removed by drawing the same lines again with XOR. That is
  much cheaper than clearing.
* **Shared edges are drawn once.** The cube and TSL parts first make a list of
  edges. The colours of the two sides are XORed; if the result is 0
  the edge is not drawn at all.
* **Smallest box.** The TSL logo and the vector engine only copy the rectangle
  that the object needs, now and in the last frames.
* **The light on the intro logo** is two blits: light AND NOT logo stencil, then a
  cookie cut. The planes are interleaved, so one blit takes all five.
* **Picture fade.** Each pair of lines has its own 32 colours in the copper list. A
  window of 16 pairs moves down and fades only those. For the fade-out the
  copper list is cut after the first palette, and 32 colours are enough.

### Mathematics

* **No `mul` for the dots.** A 256x128 table holds all products. Nine lookups
  rotate a dot, and the coefficients are written as low bytes into the
  instructions. The screen is 32 bytes wide, so y*32 is a mask.
* **Sine and cosine in one `movem.w`.** The vector tables store them in pairs.
* **Logos** use a table of products and a table of reciprocals: no `muls`, no `divs`.
* **Bobs without sorting.** They have a fixed distance in z. The routine only
  starts at another place in the list, so the nearest is always the last one.
* **Speeds run at 50 Hz.** The vector engine adds speeds to angles in the
  interrupt, with the speeds patched into the code. When a frame takes longer, the
  movement stays correct.
* **Circles** in objects become 16-corner polygons when the object starts.
* **The tube** changes its shape by moving the radius and z of 7 rings to
  the next shape in 129 steps.
* **The camera** in the TSL part follows the last point of the object by 1/8 of the
  distance each frame. The movement list moves that invisible point.
* **Random numbers** for the bobs: five instructions that write into each
  other's operands in a circle.
* **Clipping by table.** The y table of the stars holds 0 for lines above the screen.
* **Stars in 7 colours.** A star sets bits in one to three planes, depending on z.
* **Text in front, but only when you can see it.** Each line of the credits
  changes `BPLCON2`. A line that is still black stays behind the stars.

### Packing

* **Balls:** one bit per byte (zero or not) and then the bytes that are not zero.
  290 KB become 174 KB. They are unpacked *backwards over themselves* up
  to the end of memory. Only the middle 149 lines are animated.
* **Spaceship:** one bit for 8 pixels; 0 means all four planes are empty.

## Hidden and unused routines

| Where | What |
|---|---|
| **`PackAnim`**, `theend/balls.s` | **The packer of the ball animation.** The tool that made the data is still in the finished demo. It reads `$39000-$7fb80` and writes the bits to `$28000` and the bytes to `$30d70`. Nothing calls it. |
| `PanelUp`, `PanelDown`, `main/script.s` | The panel slides out at the top and back again. Commands `$82` and `$83`: they work, but the script never uses them. |
| Commands 4 and 9, `main/script.s` | Colour bars again, and a second text command. |
| `ShipSway`, `main/ship.s` | Moves the window with the spaceship from side to side and up and down. The ship routine still updates its angle. |
| `TslMoveReset`, `tsl/rotate.s` | Starts the movement of the logo again. |
| `IrqOther`, `theend/main.s` | An interrupt routine that clears everything except the vertical blank. |
| `mt_end`, `theend/replay.s` | Stops the music. The reset does it instead. |
| `SeekZero`, `intro/loader.s` and `main/start.s` | Moves the head to cylinder 0. |
| `PanelPal2`, `TextPal5`, `Logo1Pal`, 7 colours in `callparts.s` | Palettes that are not used. |
| `Plane_2`, `vectors/objects.s` | One line for the plane that is not in its surface list. |

### For the user

* **Left mouse button** during the TSL logo: skip it.
* **Right mouse button** during the credits: hold the page. (This one is announced
  on the last page.)
* **A message in the boot block**, for people with a disk monitor: *"What the hell are
  you doing in my boot? Get out of here before I destroy your diskdrive!"*
  It does no such thing.
* The song in the credits has two notes in its sample names: *"the samples are
  38k"*, *"the patterns 10k"*.

## Forgotten data on the disk

Saving a program as whole cylinders also saves whatever was in memory behind it.
All of this is kept in `data/leftovers/`.

| Cylinder | File | What |
|---|---|---|
| **72-79** | `old_balls_cyl72.bin` | **88876 bytes that are never loaded.** They are the last part of the packed ball animation, the same bytes as on cylinder 63-71, but in another place. So an older version of the last file was about 90 KB longer or was stored further back, and the new one was written over it. |
| 71 | `theend_tail.bin` | A piece of the screen with the text *"the memory is now empty, so we have to load..."* - the page that is shown just before this file is loaded. |
| 37 | `vectors_tail.bin` | A piece of the unpacked ball picture. It was at exactly the same address (`$3f95c-$403ff`), so the last part had been running before the vector file was saved. |
| 43 | `picture_tail.bin` | The first `$120` bytes of the copper list that the picture routine makes when it runs: saved after a test. |
| 34 | `main_tail.bin` | Empty except for three bytes, 46 apart: three lines of a screen of the vector part. |
| 9 | `intro_tail.bin` | A fragment of a one-plane picture, 32 bytes wide. We don't know what it is. |

## Bugs

None of them is visible, or they would have been found.

* **Volume fades twice** (`mt_setvol`, intro): command C saves the volume *after* the
  master volume, and the next effect applies it again. In the replay of the last
  part this is repaired, so somebody noticed.
* **Only 128 of 200 stars are random** (`StarRandom`): the loop counts 384 words,
  but 600 are used. The other 72 stars are whatever was in memory.
* **A table that is too long** (`CredInit`): the y table runs over the first 17
  words of the 1/z table.
* **Too short** (`TslOldIrq`): a long word is saved in a word. It destroys a
  table entry for one bitplane, which is not used.
* **Wrong vector** (`EndMusicOut`): a pointer is written to `$4e` instead of,
  probably, `$6c`.
* **The loader damages its own track:** the MFM buffer of the intro lies where the
  second side of cylinder 9 is loaded. Only leftovers are there.
* **508 or 509?** The text says 508 dots. The loop makes 509.
* The scroll text ends with "end of line" and then shows spaces for the rest of the demo.

## Directories

| | |
|---|---|
| `src/` | the sources; `hardware.i` has the register names |
| `data/` | pictures (`name_WxHxPLANES.raw`, interleaved; `_ni` = one plane after the other), music, tables, animations, leftovers |
| `tools/maps/` | for each program: names, comments and types for every address |
| `tools/disasm.py` | makes `src/` and `data/` from the disk and a map |
| `tools/build_globaltrash.py` | the build described above |
| `tools/rundisk.py` | small emulator that boots the disk and takes screenshots; used to check what each part does |
| `tools/build.py` | belongs to another demo and is not used here |
