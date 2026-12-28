#!/bin/bash
# On Linux or WSL, after setup.sh: bash build.sh -> roms/smash-perf.z64 (the game with the optimizations)
#   19xx       the optimized game with 19XX Tournament Edition's features;  19xx meter: its benchmark
#              19xx script 1 to 9: tries its features by itself, see src/sc/sc19xx_test.h
#   original   the game with every change off: has to be identical to the US ROM
#   meter      the benchmark, optimized;  base: the benchmark without the optimizations
#   ablate 4   stage 4 eight times, a part of the picture off each time (14: buffers moved instead; 24: stage layers, optimized build)
#   fighters 1 or 2   Dream Land with four of one fighter each time (1: Mario to Falcon, 2: Luigi to Ness)
#   fighters 3   the slowest fighters on the slowest stages (fighters 3 base: without the optimizations)
#   profile    the benchmark, sampling what the CPU is at
#   reboot     the benchmark, rebooting at the first results
# The source is edited in decomp/ here and built in ~/smash64-build (SMASH64_BUILD): much faster than a Windows disk from WSL.
set -eo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
b="${SMASH64_BUILD:-$HOME/smash64-build}"
gcc="$(command -v "${N64_GCC:-mips64-elf-gcc}")" || { echo "mips64-elf-gcc not found: see README.md"; exit 1; }
x19=0; script=; flag=0; reboot=0; opt=1; ablate=; fighters=; profile=0; name=smash-perf
case "$1" in
  19xx) x19=1; name=smash-19xx; [ "$2" = meter ] && { flag=1; name=$name-meter; }; [ "$2" = script ] && { script=$3; name=$name-script$3; };;
  original) opt=0; name=smash-original;;
  meter) flag=1; name=smash-perf-meter;;
  base) flag=1; opt=0; name=smash-perf-base;;
  reboot) flag=1; reboot=1; name=smash-perf-reboot;;
  ablate) flag=1; opt=0; ablate=${2:-1}; [ $ablate -gt 20 ] && opt=1; name=smash-perf-ablate$ablate;;
  profile) flag=1; profile=1; name=smash-perf-profile;;
  fighters) flag=1; fighters=${2:-1}; name=smash-perf-fighters$fighters; [ "$3" = base ] && { opt=0; name=$name-base; };;
  '') ;; *) echo "unknown: $1"; exit 1;;
esac
# The original has a folder of its own: the structures differ, so changing over would mean building everything again
if [ $opt = 0 ]; then
  [ -d "$b-original" ] || { cp -a "$b" "$b-original"; find "$b-original/src" -name '*.c' -not -path '*/relocData/*' -exec touch {} +; }
  b="$b-original"
fi
changed=$(rsync -rc --out-format='changed: %n' "$here/decomp/src" "$here/decomp/include" "$here/decomp/symbols" "$here/decomp/Makefile" "$b/")
echo "$changed"
cd "$b"
# make knows which headers a file uses only for GCC's files (it would take clang for the others)
if grep -q '\.h$' <<< "$changed"; then find src -name '*.c' -not -path '*/relocData/*' -exec touch {} +; fi
# make doesn't notice a changed flag, so rebuild the files that use it
touch src/sc/scmanager.c src/sc/sccommon/scvsbattle.c src/sc/sccommon/scautodemo.c
[ "$(cat .perf_script 2>/dev/null)" = "$script" ] || { touch src/sys/controller.c; echo "$script" > .perf_script; }
[ "$(cat .perf_19xx 2>/dev/null)" = "$x19" ] || { grep -rlE 'PERF_19XX|SC19XX_' src --include=*.c | xargs touch; echo $x19 > .perf_19xx; }
# Built by GCC when optimizing (GCC="" bash build.sh ... leaves them to the original compiler)
gccfiles="${GCC-$(tr '\n' ' ' < "$here/gcc-files.txt")}"
[ $opt = 0 ] && gccfiles=
# These for size: the main program has no room
gccsmall="${GCCSMALL-sys/objdisplay sys/objman}"
key="$opt $gccfiles / $gccsmall"
[ "$(cat .perf_opt 2>/dev/null)" = "$key" ] || { touch src/sys/taskman.c src/sys/controller.c src/sc/sc1pmode/sc1p{game,trainingmode,bonusstage}.c; grep -rlE "G_RM_AA_(ZB_)?OPA_SURF" src --include=*.c | xargs touch; for f in $gccfiles $(sed "s/^[01]//" .perf_opt 2>/dev/null); do [ -f src/$f.c ] && touch src/$f.c; done; echo "$key" > .perf_opt; }
# The busiest functions together, so that they don't push each other out of the cache
ld=perf.ld; hot="${HOT-$here/hot.txt}"; [ $opt = 1 ] && [ -f "$hot" ] || hot=/dev/null; python3 "$here/hot_ld.py" .splat/us/smashbrothers.ld "$hot" $ld
rm -f build/smashbrothers.us.elf
# (two of the sound's functions are given there by their distance from ones that n_pulls.c has now)
const=; [ $opt = 1 ] && { const=perf.constants.txt; grep -v '^n_al[A-Za-z]* = n_al[A-Za-z]* +' symbols/linker_constants.txt > $const; }
make -j16 COLOR=0 PERF_LD=$ld PERF_CONSTANTS=$const PERF_OPT=$opt PERF_GCC="$gcc" PERF_GCC_FILES="$gccfiles" PERF_GCC_SMALL="$gccsmall" PERF_19XX=$x19 PERF_SCRIPT=$script PERF_METER=$flag PERF_TEST_REBOOT=$reboot PERF_ABLATE=$ablate PERF_FIGHTERS=$fighters PERF_PROFILE=$profile > build.log 2>&1 || { grep -nE 'rror|\*\*\*' build.log | head -20; exit 1; }
# The memory map is fixed: code added to the main program would silently land on the scene manager
sym() { mips-linux-gnu-nm build/smashbrothers.us.elf | awk -v s="$1" '$3 == s { print $1 }'; }
for pair in main_BSS_END:scmanager_VRAM scmanager_BSS_END:gSYZBuffer framebuffer_VRAM_END:0; do
  end=$(sym ${pair%:*}); next=${pair#*:}; [ "$next" = 0 ] && next=803fe701 || next=$(sym $next)
  [[ "$end" > "$next" ]] && { echo "TOO BIG: ${pair%:*} $end is past $next"; exit 1; }
done
mkdir -p "$here/roms"
# The graphics chip needs these on 64 bytes: see hot_ld.py
for buffer in gSYZBuffer gSYFramebufferSets; do [ $((0x$(sym $buffer) % 64)) = 0 ] || { echo "MISALIGNED: $buffer $(sym $buffer)"; exit 1; }; done
cp build/smashbrothers.us.z64 "$here/roms/$name.z64"
cp build/smashbrothers.us.elf "$here/roms/$name.elf"
cmp -s build/smashbrothers.us.z64 baserom.us.z64 && echo "identical to the original ROM" || echo "differs from the original ROM"
ls -l "$here/roms/$name.z64"
