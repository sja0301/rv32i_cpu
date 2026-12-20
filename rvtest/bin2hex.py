#!/usr/bin/env python3
# Convert a raw binary into $readmemh format: one little-endian 32-bit word per line.
import sys, struct

b = open(sys.argv[1], 'rb').read()
b += b'\0' * (-len(b) % 4)
with open(sys.argv[2], 'w') as f:
    for i in range(0, len(b), 4):
        f.write('%08x\n' % struct.unpack('<I', b[i:i+4])[0])
