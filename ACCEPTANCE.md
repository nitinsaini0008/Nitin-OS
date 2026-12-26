# Nitin OS update — acceptance checklist (26 Dec 2026)
Target: power on -> fast Nitin-branded graphical login (nitin/nitin) -> Xfce Kali-style
desktop, all default Kali tools, 60 nitin- commands, sudo su, USB/cable/network/WiFi.
Kali original behaviour/language unchanged; Nitin additions are additional only.

- [ ] Boot: no systemd red/green lines, Plymouth Nitin splash, login fast (timed)
- [ ] Login screen: Nitin wallpaper/logo, no KALI branding anywhere visible
- [ ] Keyboard types at real login: cold boot, restart, shutdown+boot (3 cycles)
- [ ] Desktop + terminal open; banner shows; no underline under typed words;
      autocomplete/autosuggestions work like Kali
- [ ] nitin-help lists all 60 commands, every one with description
- [ ] Every command runs (--help + real run where safe in VM smoke)
- [ ] sudo su works; nmap/msfconsole/etc present; network up in VM
- [ ] 12 Nitin wallpapers in /usr/share/backgrounds/nitin-os
- [ ] nitin-password change survives restart (no reset service)
- [ ] Update package applies on installed system without ISO download;
      live-mode loss on restart stated honestly
- [ ] ISO parts merge -> SHA-256 matches boot-tested ISO; checksums published
NOT covered by VM test: real WiFi hardware, physical USB devices, VMware-specific
keyboard path on Nitin's laptop (he tests after approval, before public release).
