# Super Smash Bros. (N64) at 60 fps with four players

Patches that make four-player matches in Super Smash Bros. (US) run at about 60 fps on a real Nintendo 64, with the
gameplay unchanged. There are two versions:

| Patch | What it gives |
|---|---|
| [`patches/smash64-60fps.xdelta`](patches/smash64-60fps.xdelta) | The original game, faster |
| [`patches/smash64-19xx-60fps.xdelta`](patches/smash64-19xx-60fps.xdelta) | The same, with the features of 19XX Tournament Edition |

There is no ROM here. You need your own copy of the US version.

## Applying a patch
Pick one. Both go straight over the original game, not over each other and not over a 19XX ROM.

**Windows:** download this repository (Code > Download ZIP), extract it, and drag your ROM onto one of
these two files:
- `DRAG ROM HERE - 60 fps.bat` for the original game, faster
- `DRAG ROM HERE - 19XX 60 fps.bat` for the version with 19XX's features

It checks that it's the right ROM and puts the patched copy next to yours. Yours isn't changed.
Windows may warn about a downloaded file: More info > Run anyway.

**Anything else:** use any xdelta3 patcher (Delta Patcher, xdeltaUI, or `xdelta3 -d -s original.z64 patch.xdelta patched.z64`).

| File | MD5 |
|---|---|
| Original: US version, `.z64` format | `f7c52568a31aadf26e14dc2b6416b2ed` |
| Patched: 60 fps | `37c08f40c0d1b303ddd3ec4931cf0977` |
| Patched: 19XX, 60 fps | `5b01d0397314619e15ad8ca09c36e960` |

## How fast it is
Measured on an N64 with the Expansion Pak and an EverDrive X7: four different level 9 CPUs, 20 seconds a stage. The most
the console can show is 59.83.

| Stage | Original | 60 fps version |
|---|---|---|
| Dream Land | 53 | 59.8 |
| Planet Zebes | 50 | 59.4 |
| Peach's Castle | 53 | 59.5 |
| Congo Jungle | 43 | 59.4 |
| Sector Z | 50 | 59.5 |
| Yoshi's Island | 51 | 59.6 |
| Saffron City | 54 | 59.4 |
| Hyrule Castle | 52 | 59.8 |

The 19XX version averaged 59.3 over the same stages, with Saffron City the lowest at 57.1 (its fights play out
differently, so don't compare stage by stage).

Four of the same heavy character is the worst case, and still dips:

| Fight | Original | 60 fps version |
|---|---|---|
| 4 Donkey Kong, Planet Zebes | 42.7 | 54.8 |
| 4 Link, Planet Zebes | 46.0 | 55.4 |
| 4 Donkey Kong, Saffron City | 43.4 | 56.6 |
| 4 Ness, Planet Zebes | 46.6 | 56.6 |
| 4 Donkey Kong, Congo Jungle | 39.3 | 56.8 |
| 4 Link, Saffron City | 45.7 | 57.9 |
| 4 Link, Congo Jungle | 42.1 | 58.0 |
| 4 Ness, Yoshi's Island | 52.7 | 59.2 |

## Not tested yet
- Nobody has played it with a controller: the matches were CPUs and scripted buttons. Reports are welcome.
- The 1P game and the bonus stages.
- An N64 without the Expansion Pak. It should run, but slower: the biggest gain needs the Pak.
- The music on the two stages the 19XX version adds.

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
4. 143 files are built by a modern GCC instead of the original compiler.
5. A game update that comes too late is made up for (up to two), so short bursts no longer cause slow motion.
6. Data that is used together sits together in memory, and new drawing data isn't read before it is written: about 7%
   less CPU time.
7. Background strips below the screen aren't loaded.

To check that gameplay didn't change, a benchmark hashes every fighter's position, damage and status and the random
seed at every update. All eight fights came out the same with and without the optimizations.

## Building it
The changes are in [`source/smash64-60fps.patch`](source/smash64-60fps.patch), against commit `2a299c0` of the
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

## Credits
- [ssb-decomp-re](https://github.com/VetriTheRetri/ssb-decomp-re), the decompilation all of this is built on, by
  VetriTheRetri and its contributors.
- [19XX](https://github.com/jordanbarkley/19XX) by Cyjorg, Fray, tehz, MarioReincarnate, bit, CEnnis, Danny_SsB and
  Madao. Its features were written again in C here. The stage icons are 19XX's own artwork.
- [xdelta](https://github.com/jmacd/xdelta) 3.3.0 by Joshua MacDonald, in `xdelta3/`, under the Apache License 2.0
  (`xdelta3/LICENSE`). It is the project's own 32-bit Windows build, unchanged.
- Written with [Claude Code](https://claude.com/claude-code).

Super Smash Bros. belongs to Nintendo and HAL Laboratory. This is a fan project, not affiliated with them.
