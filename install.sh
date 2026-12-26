#!/bin/bash
# Nitin OS one-click installer.
set -euo pipefail
cd "$(dirname "$0")"

# If commands are not next to this script, download the full package.
if [ ! -d commands ]; then
  base="${NITIN_UPDATE_BASE:-https://github.com/nitinsaini0008/Nitin-OS/releases/latest/download}"
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' EXIT
  curl -fsSL "$base/nitin-os.tar.gz" -o "$tmp/nitin-os.tar.gz"
  tar -xzf "$tmp/nitin-os.tar.gz" -C "$tmp"
  cd "$tmp/nitin-os"
fi

# Check every command with SHA-256 before installing.
sha256sum -c SHA256SUMS

if [ "${NITIN_SKIP_PACKAGES:-}" != "1" ]; then
  sudo apt-get update
  sudo apt-get install -y --no-install-recommends \
    curl wget ca-certificates gnupg sudo iproute2 iputils-ping procps \
    util-linux nano less openssl ufw lynis clamav yara cryptsetup \
    dnsutils pciutils python3 file nmap tcpdump traceroute whois \
    netcat-openbsd git vim zsh zsh-syntax-highlighting zsh-autosuggestions figlet
  # Kali tools repository (low priority, tools only)
  curl -fsSL https://archive.kali.org/archive-keyring.gpg | sudo tee /usr/share/keyrings/kali-archive-keyring.gpg >/dev/null
  echo 'deb [signed-by=/usr/share/keyrings/kali-archive-keyring.gpg] https://http.kali.org/kali kali-rolling main contrib non-free non-free-firmware' | sudo tee /etc/apt/sources.list.d/kali.list >/dev/null
  printf 'Package: *\nPin: release o=Kali\nPin-Priority: 50\n' | sudo tee /etc/apt/preferences.d/kali >/dev/null
  sudo apt-get update
  sudo apt-get install -y -t kali-rolling --no-install-recommends \
    metasploit-framework sqlmap hydra john hashcat aircrack-ng nikto \
    gobuster tshark seclists wordlists exploitdb enum4linux smbclient \
    dnsenum whatweb wafw00f impacket-scripts netexec responder || \
    echo "Some Kali tools could not install. Core Nitin OS is ready."
  sudo apt-get install -y -t kali-rolling --no-install-recommends \
    kali-desktop-xfce lightdm xserver-xorg xfce4-terminal thunar \
    mousepad ristretto firefox-esr network-manager-gnome kali-themes \
    kali-wallpapers fonts-dejavu || echo "GUI install skipped."
  # Cloudflared
  curl -fsSL https://pkg.cloudflare.com/cloudflare-main.gpg | sudo tee /usr/share/keyrings/cloudflare-main.gpg >/dev/null
  echo 'deb [signed-by=/usr/share/keyrings/cloudflare-main.gpg] https://pkg.cloudflare.com/cloudflared any main' | sudo tee /etc/apt/sources.list.d/cloudflared.list >/dev/null
  # Chrome
  curl -fsSL https://dl.google.com/linux/linux_signing_key.pub | sudo tee /usr/share/keyrings/google-chrome.asc >/dev/null
  echo 'deb [arch=amd64 signed-by=/usr/share/keyrings/google-chrome.asc] https://dl.google.com/linux/chrome/deb/ stable main' | sudo tee /etc/apt/sources.list.d/google-chrome.list >/dev/null
  sudo apt-get update
  sudo apt-get install -y --no-install-recommends cloudflared google-chrome-stable
fi

# Install commands with correct permission.
sudo install -m 755 commands/nitin commands/nitin-* /usr/local/bin/

# Save version last, only after all checks pass.
cat VERSION | sudo tee /etc/nitin-version >/dev/null

echo "Nitin OS $(cat VERSION) installed."
echo "Run: nitin-help"
