#!/usr/bin/env python3
"""hot_ld.py <in.ld> <hot.txt> <out.ld>: the linker script with the busiest functions first in their part of the
program, in the order of hot.txt (lines: "main|ovl2|ovl3 function" or "main pad 64"). hot.py makes hot.txt."""
import re, sys
s = open(sys.argv[1]).read()
hot = {}
for l in open(sys.argv[2]):
    f = l.split('#')[0].split()
    if f: hot.setdefault(f[0], []).append(f[1:])
s = re.sub(r'\.o\(\.text\)', '.o(.text .text.*)', s)  # GCC's functions each have a section of their own
for part, rows in hot.items():
    at = f'        {part}_TEXT_START = .;\n'
    assert s.count(at) == 1, part
    out = [f'        . += {r[1]};\n' if r[0] == 'pad' else f'        *(.text.{r[0]});\n' for r in rows]
    s = s.replace(at, at + ''.join(out))
open(sys.argv[3], 'w').write(s)
