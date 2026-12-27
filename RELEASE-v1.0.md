# Nitin OS 1.0

Nitin OS is a cybersecurity operating system by **Nitin Kumar Saini**. Full Kali-style desktop with all default Kali tools, plus 62 easy `nitin-` commands, premium Nitin branding, and top apps ready on the desktop.

## Download — Simple Steps

1. Download all files and keep them in **one folder**:
   - [Part 1 — Nitin-OS.iso.part000](https://github.com/nitinsaini0008/Nitin-OS/releases/latest/download/Nitin-OS.iso.part000)
   - [Part 2 — Nitin-OS.iso.part001](https://github.com/nitinsaini0008/Nitin-OS/releases/latest/download/Nitin-OS.iso.part001)
   - [Part 3 — Nitin-OS.iso.part002](https://github.com/nitinsaini0008/Nitin-OS/releases/latest/download/Nitin-OS.iso.part002)
   - [Part 4 — Nitin-OS.iso.part003](https://github.com/nitinsaini0008/Nitin-OS/releases/latest/download/Nitin-OS.iso.part003)
   - [SHA256SUMS-ISO](https://github.com/nitinsaini0008/Nitin-OS/releases/latest/download/SHA256SUMS-ISO)
   - [Merge file — Merge.bat](https://github.com/nitinsaini0008/Nitin-OS/releases/latest/download/Merge.bat)
2. Double-click **Merge.bat** — all 4 parts join and `Nitin-OS.iso` (about 7.3 GB) is created in the same folder. If Windows shows a security warning, click **Run**.
3. Verify the ISO (optional, recommended): open PowerShell in that folder and run `Get-FileHash Nitin-OS.iso` — the hash must match the first line of `SHA256SUMS-ISO`.
4. Run the ISO in a virtual machine (VMware / VirtualBox), or write it to a bootable pen drive.

## Virtual Machine Setup (VMware / VirtualBox)

- Guest type: **Debian 12.x 64-bit** (or Linux 64-bit)
- RAM: **4 GB or more** · CPU: **2 cores** · Disk: **40 GB**
- Attach `Nitin-OS.iso` as the CD/DVD drive and power on.
- For `nitin-phone` (phone pairing with KDE Connect), set the network adapter to **Bridged** and tick **Replicate physical network connection state**, keep the phone on the same WiFi, then accept the pairing request inside Nitin OS. Files sent from the phone arrive in the **Downloads** folder.

**Login:** username `nitin` · password `nitin`

## What is inside

- **62 `nitin-` commands** — run `nitin-help` inside Nitin OS to see every command with its meaning, or read the full Nitin OS Commands Guide (complete step-by-step description of every command: how to use it, on/off options and examples). Examples: `nitin-vpn`, `nitin-ghost`, `nitin-ip`, `nitin-scan`, `nitin-locker`, `nitin-report`, `nitin-siem`, `nitin-netfix`.
- **`nitin-vpn` country menu** — choose USA, Germany, Russia, Canada, Japan, Korea or Thailand. Note: free servers change all the time, so Germany/Russia servers may not be available every time; the command tells you honestly which countries are available. These are free volunteer servers, so a server can fail sometimes — the command automatically tries the next server, and you can try another country. Check your public IP with `nitin-vpn status` (note: `nitin-ip` shows the local VM IP, not the public IP).
- **Desktop apps ready** — WhatsApp, YouTube, Chrome, VLC, Telegram, Spotify, Muse, VS Code, Burp Suite, Wireshark, Metasploit, Aircrack-ng, Nmap, Report Maker and Nitin SIEM. All other apps are in the applications menu.
- **Ethical hacking tools inbuilt** — Burp Suite, Aircrack-ng, John, Hydra, SQLMap, Nikto, Gobuster, Metasploit, Suricata and Snort (IDS/IPS), plus all default Kali tools. `git clone` also works.
- **Strong wordlist included** — rockyou password list at `/usr/share/wordlists/rockyou.txt`.
- **Premium Nitin branding** — Nitin logo login screen, desktop wallpaper and 12 logo wallpapers.
- **Fast and clean boot** — power on, straight to the login screen.
- **Report Maker** — enter your data and get a full professional report.
- **Nitin SIEM** — failed logins, system errors, IDS alerts and listening ports in one place.
- **Two modes** — `nitin-windows` for a Windows-like look, `nitin-kali` for the full Kali-style desktop.

*By Nitin Kumar Saini*
