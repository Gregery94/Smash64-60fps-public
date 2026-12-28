#!/bin/bash
# bash setup.sh /path/to/your/smash64.z64
# Gets the decompilation, puts the changes in and does the first build. On Linux or WSL (x86-64); see README.md.
set -eo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
b="${SMASH64_BUILD:-$HOME/smash64-build}"
commit=2a299c082d09df5f01d2f7fbb1bcca53fcfa1f50
rom="$1"
[ -f "$rom" ] || { echo "usage: bash setup.sh /path/to/your/smash64.z64"; exit 1; }
echo "e2929e10fccc0aa84e5776227e798abc07cedabf  $rom" | sha1sum -c --quiet || { echo "That isn't the US version in .z64 format."; exit 1; }
for d in "$here/decomp" "$b" "$b-original"; do [ -e "$d" ] && { echo "$d exists already: move it away first"; exit 1; }; done

git clone https://github.com/VetriTheRetri/ssb-decomp-re.git "$here/decomp"
cd "$here/decomp"
git -c advice.detachedHead=false checkout -q $commit
cp -a "$here/decomp" "$b"
git apply --whitespace=nowarn "$here/source/smash64-optimized.patch"

cd "$b"
cp "$rom" baserom.us.z64
if [ -n "$TOOLS_FROM" ]; then  # another checkout of the decompilation whose tools are installed already
  git submodule update --init --recursive
  cp -a "$TOOLS_FROM"/tools/{ido-recomp,ido-irix4,vpk0cmd,halAssetTool} tools/
  [ -d "$TOOLS_FROM/.venv" ] && cp -a "$TOOLS_FROM/.venv" .
else
  bash installDependencies.sh  # upstream's: asks for your password to install packages
fi
make extract COLOR=0 > extract.log 2>&1 || { tail -20 extract.log; exit 1; }
make -j"$(nproc)" COLOR=0 > build.log 2>&1 || { grep -nE 'rror|\*\*\*' build.log | head -20; exit 1; }
cmp build/smashbrothers.us.z64 baserom.us.z64 && echo "The unchanged source builds the original ROM. Now: bash build.sh"
