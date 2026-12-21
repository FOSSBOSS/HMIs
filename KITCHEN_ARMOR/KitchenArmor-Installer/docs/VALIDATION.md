# Release acceptance checklist

Use this list on the **newly built SD**, not just the developer's existing clone.
The scripts are a candidate reconstruction; the working reference system was
assembled interactively and is not proof of a fresh install.

## Build host

- [ ] `./tests/check.sh` passes.
- [ ] Verified boot prefix and its SHA-256 are present; redistribution authorized.
- [ ] Board is the matching KA22PCAPAIO3 / RK3399_DOUBLELINE_V2.1.
- [ ] Build host version, package repository, SketchyScore commit and image SHA-256 recorded.
- [ ] `build-image.sh` completes without errors, new image checksum is generated.
- [ ] Spare SD is correctly identified, flash readback passes.

## HMI cold boot

- [ ] Factory logo / Debian boot, no Android or recovery shell unexpectedly.
- [ ] `uname -r` shows 4.4.126, `dpkg --print-architecture` shows arm64.
- [ ] `findmnt /` shows SD partition 1; `cat /etc/os-release` shows Bookworm.
- [ ] Weston appears at native panel resolution; USB touch works across the screen.
- [ ] Firefox shows the local SketchyScore application, then automatically becomes fullscreen.
- [ ] No Firefox AutoConfig error dialog.
- [ ] Touch Play: audible, clean audio at safe volume.
- [ ] `volume.sh 10%` changes audio level. Boot volume setting respected on next cold boot.
- [ ] F11 exits fullscreen; Alt+F4 returns to Weston; `sudo kitchen-browser` reopens the app.
- [ ] Weston terminal Bash has tab completion and retained history.
- [ ] Local app loads without WAN Internet (unplug Ethernet for this check).
- [ ] SSH as admin works with new credentials; remote root login rejected.
- [ ] DHCP address, DNS and time checked; `sudo apt-get update` tested on device if network permitted.
- [ ] `/etc/kitchen-no-kiosk` prevents application startup; removing it restores the behavior.
- [ ] Factory Android remains bootable when the HMI is powered off and SD is removed.
- [ ] Warm reboot result recorded separately. Failure remains a known limitation, not a release pass.

## Helpful diagnostics

```bash
sudo kitchen-diagnostics
sudo cat /var/log/weston.log
sudo tail -n 100 /var/log/kitchen-kiosk.log
sudo amixer -c 0 scontents
sudo cat /sys/kernel/debug/gpio  # read only, if debugfs is available
```

If ALSA is silent, close Firefox and test the hardware directly at moderate
volume (`sudo speaker-test -D plughw:0,0 -c 2 -t sine -f 440 -l 1`). If the
speaker works but Web Audio is silent, inspect the PulseAudio sink and input
lists in the diagnostics. A sink input on the analog sink while SketchyScore
plays is expected. If no input appears, check Firefox and page playback.
If the app page does not load, `curl -I http://127.0.0.1:8000/` must return HTTP
200; inspect the KS entry in `/etc/inittab`.

Record test date, board revision, image checksum, failures, and any changes.
Do not publish a "tested" release until these steps have been completed.
