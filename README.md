# Super Smash Bros. (N64), optimized for four players

Patches that make four-player matches in Super Smash Bros. (US) run much faster on a real Nintendo 64, with the
gameplay unchanged. There are three versions:

| Patch | What it gives |
|---|---|
| [`patches/smash64-optimized.xdelta`](patches/smash64-optimized.xdelta) | The original game, faster |
| [`patches/smash64-19xx-optimized.xdelta`](patches/smash64-19xx-optimized.xdelta) | The same, with the features of 19XX Tournament Edition |
| [`patches/smash-remix-2.0.1-optimized.xdelta`](patches/smash-remix-2.0.1-optimized.xdelta) | Smash Remix 2.0.1, faster. Needs the Expansion Pak |

There is no ROM here. You need your own copy of the US version.

## Applying a patch
All three go straight over the original game: not over each other, not over a 19XX ROM and not over a Smash Remix ROM.

**Windows:** download this repository (Code > Download ZIP), extract it, and drag your ROM onto
`DRAG ROM HERE - makes all three.bat`.

It checks that it's the right ROM and puts three patched copies next to yours. Yours isn't changed.
Windows may warn about a downloaded file: More info > Run anyway.

**Anything else:** use any xdelta3 patcher (Delta Patcher, xdeltaUI, or `xdelta3 -d -s original.z64 patch.xdelta patched.z64`).

| File | MD5 |
|---|---|
| Original: US version, `.z64` format | `f7c52568a31aadf26e14dc2b6416b2ed` |
| Patched: optimized | `5d7a8d0655b4b5c05d1ab4157da63477` |
| Patched: 19XX, optimized | `27e9aa4e11376ed0c1ab76e33dc1106e` |
| Patched: Smash Remix 2.0.1, optimized | `baada87a7efd3568eb529d2725eb2059` |

## How fast it is
Frames per second, measured on an N64 with the Expansion Pak and an EverDrive X7: four level 9 CPUs, 20 seconds a fight.
The most the console can show is 59.83.

### The original game
Four different fighters:

| Stage | Original | Optimized |
|---|---|---|
| Dream Land | 52.6 | 59.8 |
| Planet Zebes | 50.1 | 59.5 |
| Peach's Castle | 53.3 | 59.5 |
| Congo Jungle | 43.2 | 59.5 |
| Sector Z | 49.9 | 59.5 |
| Yoshi's Island | 50.7 | 59.7 |
| Saffron City | 53.8 | 59.4 |
| Hyrule Castle | 51.7 | 59.8 |
| **Average** | **50.7** | **59.6** |

Four of the same heavy fighter is the worst case, and still dips:

| Fight | Original | Optimized |
|---|---|---|
| 4 Link, Planet Zebes | 46.0 | 56.6 |
| 4 Link, Congo Jungle | 42.1 | 58.3 |
| 4 Link, Saffron City | 45.7 | 58.1 |
| 4 Donkey Kong, Planet Zebes | 42.7 | 55.5 |
| 4 Donkey Kong, Congo Jungle | 39.3 | 57.1 |
| 4 Donkey Kong, Saffron City | 43.4 | 57.3 |
| 4 Ness, Planet Zebes | 46.6 | 57.5 |
| 4 Ness, Yoshi's Island | 52.7 | 59.2 |
| **Average** | **44.8** | **57.5** |

The 19XX version averaged 59.4 over the eight stages, with Saffron City the lowest at 57.4 (its fights play out
differently, so don't compare stage by stage).

### Smash Remix 2.0.1
It is a lot faster than before, but it doesn't hold 60 in busy four-player fights.

The same heavy fights as above:

| Fight | Original | Optimized |
|---|---|---|
| 4 Link, Planet Zebes | 42.6 | 51.5 |
| 4 Link, Congo Jungle | 44.3 | 54.8 |
| 4 Link, Saffron City | 45.9 | 53.9 |
| 4 Donkey Kong, Planet Zebes | 44.1 | 52.9 |
| 4 Donkey Kong, Congo Jungle | 41.1 | 56.5 |
| 4 Donkey Kong, Saffron City | 42.7 | 54.3 |
| 4 Ness, Planet Zebes | 47.1 | 55.2 |
| 4 Ness, Yoshi's Island | 50.8 | 56.6 |
| **Average** | **44.8** | **54.5** |

Four of the same fighter on Dream Land, the slowest of the tournament legal fighters we measured, items off:

| Fighters | Original | Optimized |
|---|---|---|
| 4 Roy | 43.2 | 50.6 |
| 4 Conker | 42.8 | 49.8 |
| 4 Mewtwo | 43.1 | 49.2 |
| 4 Banjo | 45.9 | 52.6 |
| 4 Bowser | 41.0 | 50.6 |
| 4 Crash | 47.9 | 54.4 |
| 4 Lucas | 47.8 | 54.1 |
| 4 Marth | 45.3 | 52.9 |
| **Average** | **44.6** | **51.8** |

Eight fights with four different fighters each, on Dream Land with items off, averaged 54.9 (original: 47.8).

## Not tested yet
- Nobody has played these new versions with a controller: the matches were CPUs and scripted buttons. Reports are welcome.
- The 1P game and the bonus stages.
- An N64 without the Expansion Pak (original game and 19XX). It should run, but slower: the biggest gain needs the Pak.
- The music on the two stages the 19XX version adds.
- Smash Remix: its special modes, and stage hazards and items on its own stages.

## The 19XX version
- Starts at the VS characters with everything unlocked. 4 stock, 8 minutes, no items, team attack on.
- Stock matches have a timer. To change it, set Rule to Time in the VS menu, choose the minutes, go back to Stock. When
  the time is up, the most stock wins. No sudden death.
- Hold Start for half a second to pause.
- While paused, hold A + B + Z + R + Start: the match starts over on the same stage.
- Battlefield and Final Destination on the stage select. Z turns stage hazards off.
- C left and right go through every costume, C up and down through its shades. Two players can share one.
- Even starting places in 1 on 1 and 2 on 2. With handicap on, the number is that player's stock.
- The game's crash screen shows without its button code.

It has the Tournament Edition's features, not the Community Edition's (hitbox display, combo meter, more stages...).

## How it was made faster
1. The picture and depth buffers are in the Expansion Pak, each in a memory bank of its own.
2. Solid surfaces no longer read the screen back while drawing.
3. Far backdrops (leaves, trees) are cut out instead of blended. Leaf edges are slightly crisper. With 2, the only
   changes to the picture we know of.
4. 148 files are built by a modern GCC instead of the original compiler.
5. A game update that comes too late is made up for (up to two), so short bursts no longer cause slow motion.
6. Data that is used together sits together in memory, and new drawing data isn't read before it is written: about 7%
   less CPU time.
7. Background strips below the screen aren't loaded.
8. Waits for the graphics chip that nothing needs are taken out of the models.
9. The video chip skips the black lines above and below the picture in fights.
10. The sound's busiest code is built by the modern GCC too.

Smash Remix changes the original game's code in memory, so it can't be built from the same source. There, the busiest
functions are replaced one by one, in Remix's own ROM. It has 1, 2, 5, 8 and 10 from this list, 3 on the original game's stages only, and a small part of 6.

To check that gameplay didn't change, a benchmark hashes every fighter's position, damage and status and the random
seed at every update. All the fights above came out the same with and
without the optimizations, in the original game and in Smash Remix. (The 19XX version has no unoptimized one to compare.)

## Building it
The changes are in [`source/smash64-optimized.patch`](source/smash64-optimized.patch), against commit `2a299c0` of the
[decompilation](https://github.com/VetriTheRetri/ssb-decomp-re). Everything is behind switches: with all of them off the
build is identical to the original ROM.

You need x86-64 Linux or WSL, and `mips64-elf-gcc` from [libdragon's toolchain](https://github.com/DragonMinded/libdragon)
(the patches here were built with GCC 16.2.0; another version gives another ROM). Point `N64_GCC` at it if it isn't in
your PATH.

```
bash setup.sh /path/to/your/smash64.z64
bash build.sh            # roms/smash-perf.z64
bash build.sh 19xx       # roms/smash-19xx.z64
bash build.sh original   # has to say "identical to the original ROM"
```

`setup.sh` runs the decompilation's own `installDependencies.sh`, which asks for your password to install packages.
`build.sh` lists its other modes at the top, such as the benchmark (`meter`).

The source of the optimized Smash Remix isn't here yet, only its patch.

## Credits
- [ssb-decomp-re](https://github.com/VetriTheRetri/ssb-decomp-re), the decompilation all of this is built on, by
  VetriTheRetri and its contributors.
- [19XX](https://github.com/jordanbarkley/19XX) by Cyjorg, Fray, tehz, MarioReincarnate, bit, CEnnis, Danny_SsB and
  Madao. Its features were written again in C here. The stage icons are 19XX's own artwork.
- [Smash Remix](https://github.com/JSsixtyfour/smashremix), organized by The_Smashfather, by the Smash Remix team. The optimized
  version is unofficial: please report problems with it here and not to them.
- [xdelta](https://github.com/jmacd/xdelta) 3.3.0 by Joshua MacDonald, in `xdelta3/`, under the Apache License 2.0
  (`xdelta3/LICENSE`). It is the project's own 32-bit Windows build, unchanged.
- Written with [Claude Code](https://claude.com/claude-code).

Super Smash Bros. belongs to Nintendo and HAL Laboratory. This is a fan project, not affiliated with them.
