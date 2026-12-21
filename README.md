# shade-seeder

Gets the world seed into a shader with a data pack and a resource pack. No mods.

`/seed` only gives the low 32 bits. The data pack also draws three numbers from a `/random` sequence seeded by the full seed and writes all four on an invisible text display in front of the player as `/lo/r1/r2/r3/`. A shader reads that text through a custom font, hides it, and brute forces the high 32 bits on the GPU in a couple of seconds. (*Tested on a Radeon 8060S*)

## Packs

| Folder                   | Install                                                                |
| ------------------------ | ---------------------------------------------------------------------- |
| `seed-datapack/`         | the world's `datapacks` folder                                         |
| `seed-resourcepack/`     | resource packs                                                         |
| `seed-debug-shaderpack/` | Iris `shaderpacks`. Draws the four numbers and the found seed top left |
| `seed-vanilla-shaders/`  | resource packs, above `seed-resourcepack`. Reads the four numbers      |

Tested on Minecraft 26.3, with and without Iris 1.12.3 and Sodium 0.9.4.

Data pack format 121, resource pack format 97.1.

## The font

`mcwind:seed` covers `0123456789-/`. Every glyph pixel is `R = character, G = column, B = 173, A = 8`. Alpha 8 is under vanilla's 0.1 cutoff, so the text never draws on its own.

Read the screen left to right as `character * 2 + (column >= 4)`. A new character starts after a gap, a change of character, or the half going from right back to left, so repeated digits still count. Each `/` ends a number.

## Finding the seed

For every `hi` in 0 to 2^32 - 1, with `seed = hi << 32 | lo`:

```
l = seed ^ 0x6A09E667F3BCC909
h = l + 0x9E3779B97F4A7C15
state = (mix13(l), mix13(h))          // Stafford mix13, then Xoroshiro128++
r = nextInt(2147483647) three times   // must equal r1, r2, r3
```

`nextInt` is Lemire's method: low 32 bits of `nextLong()` times the bound, redrawn while the low 32 bits of the product are below 2, returning the high 32 bits. `seed.glsl` has it all on `uvec2`. Exactly one `hi` should match; if more do, trust none.

## Iris

- Text is drawn by `gbuffers_entities_translucent`, falling back to `gbuffers_entities`. Sample the raw texture before vertex color and alpha test, write `frameCounter` and the character code to an SSBO entry for that screen column, and `discard`. Do the same for `shadow_entities` or the display casts a shadow which defeats the point of it being hidden.
- `composite` (one thread) reads the line and restarts the search when the numbers change. `composite_a` tests 2^24 candidates a frame, so a search takes 256 frames, under 0.5 ms each.

## Vanilla core shaders

No SSBOs or compute, so no search. Only `oit_composite.fsh` sees the numbers, and it gets the low 32 bits and r1 to r3, not the full seed.

- Improved Transparency off: `text.fsh` discards the glyphs.
- Improved Transparency on: the display goes through the translucent pass because of its `text_opacity` 254. `text.fsh` writes each glyph pixel into the 16-bit float accumulation buffer as a small marker, and `oit_composite.fsh` reads the line from it and subtracts the markers back out.

## Issues

- The data pack has to be installed on the server too.
- The vanilla path needs Improved Transparency, which is off by default.
- One display, following the nearest player. Multiplayer needs one per player.
- Anyone can still read the seed from the scoreboard, or by replacing the font.

Apache License 2.0, see `LICENSE` and `NOTICE`.

If you use this in a pack, a credit in the pack description or credits is very appreciated.
