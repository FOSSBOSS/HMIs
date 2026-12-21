#!/bin/bash
# Extract ONLY the boot area from a verified working SD image, not Android userdata.
set -euo pipefail
if [[ $# != 2 ]]; then echo "Usage: $0 WORKING-SD.img boot-assets/kitchen-boot-prefix.img" >&2; exit 2; fi
src=$(realpath "$1"); out=$(realpath -m "$2")
[[ -f $src && ! -e $out && $src != "$out" ]] || { echo 'Need an existing regular SD image and a new output file.' >&2; exit 1; }
python3 - "$src" <<'PY'
import struct,sys
with open(sys.argv[1],'rb') as f:
    m=f.read(512)
    assert m[510:512]==b'\x55\xaa', 'Missing MBR signature'
    assert struct.unpack_from('<I',m,454)[0]==524288, 'Unexpected first partition start; expected 256 MiB'
    f.seek(60*1024*1024)
    assert f.read(4)==b'KRNL', 'No Rockchip KRNL header at 60 MiB'
    f.seek(0,2)
    assert f.tell()>=256*1024*1024, 'Truncated image'
PY
mkdir -p "$(dirname "$out")"
dd if="$src" of="$out" bs=1M count=92 iflag=fullblock status=progress
[[ $(stat -c %s "$out") == 96468992 ]]
(cd "$(dirname "$out")"; sha256sum "$(basename "$out")" > "$(basename "$out").sha256")
echo "Boot prefix exported: $out (92 MiB). Review vendor firmware redistribution rights before publishing."
