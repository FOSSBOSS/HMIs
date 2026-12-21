#!/bin/bash
# Host-only smoke test. No loop devices, mounts, network or real disks.
set -euo pipefail
cd "$(dirname "$0")/.."
for f in install.sh scripts/*.sh config/kitchen-{gui,audio,kiosk,browser,diagnostics} config/volume.sh tests/check.sh; do
    bash -n "$f"
done
sh -n config/kitchen-gui
if command -v node >/dev/null; then
    node --check config/kitchen-fullscreen.js
    node --check < config/kitchen.cfg
fi
T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT
python3 - "$T/synthetic.img" <<'PY'
import struct,sys
with open(sys.argv[1],'wb') as f:
    f.truncate(257*1024*1024)
    m=bytearray(512)
    m[450]=0x83
    struct.pack_into('<II',m,454,524288,2048)
    m[510:512]=b'\x55\xaa'
    f.seek(0); f.write(m)
    f.seek(60*1024*1024); f.write(b'KRNLsynthetic-not-bootable')
PY
./scripts/export-boot.sh "$T/synthetic.img" "$T/boot.img"
(cd "$T"; sha256sum -c boot.img.sha256)
cmp -n $((92*1024*1024)) "$T/synthetic.img" "$T/boot.img"
if ./scripts/export-boot.sh "$T/synthetic.img" "$T/boot.img" >/dev/null 2>&1; then echo 'FAIL: overwritten output'; exit 1; fi
printf bad > "$T/bad.img"
if ./scripts/export-boot.sh "$T/bad.img" "$T/rejected.img" >/dev/null 2>&1; then echo 'FAIL: invalid image accepted'; exit 1; fi
[[ ! -e $T/rejected.img ]]
echo 'PASS: shell syntax, optional JS syntax, boot export, checksum and rejection tests.'
echo 'No hardware, actual boot asset, package installation, or full-image build tested.'
