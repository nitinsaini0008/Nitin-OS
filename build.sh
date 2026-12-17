#!/bin/bash
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y debootstrap ca-certificates squashfs-tools grub-pc-bin grub-efi-amd64-bin grub-common mtools xorriso dosfstools curl sudo file python3-pil fonts-dejavu
# Test installer and cumulative update before building.
NITIN_SKIP_PACKAGES=1 bash install.sh
test "$(nitin-help | grep -c '^nitin-')" = 17
bash test-update.sh
r=/tmp/rootfs
rm -rf "$r" iso
debootstrap --variant=minbase --include=ca-certificates --arch=amd64 trixie "$r" https://deb.debian.org/debian
mount -t proc proc "$r/proc"
mount --bind /dev "$r/dev"
mount -t sysfs sysfs "$r/sys"
printf '#!/bin/sh\nexit 101\n' > "$r/usr/sbin/policy-rc.d"
chmod +x "$r/usr/sbin/policy-rc.d"
echo 'deb http://deb.debian.org/debian trixie main' > "$r/etc/apt/sources.list"
echo 'deb https://security.debian.org/debian-security trixie-security main' >> "$r/etc/apt/sources.list"
curl -fsSL https://pkg.cloudflare.com/cloudflare-main.gpg -o "$r/usr/share/keyrings/cloudflare-main.gpg"
echo 'deb [signed-by=/usr/share/keyrings/cloudflare-main.gpg] https://pkg.cloudflare.com/cloudflared any main' > "$r/etc/apt/sources.list.d/cloudflared.list"
curl -fsSL https://dl.google.com/linux/linux_signing_key.pub -o "$r/usr/share/keyrings/google-chrome.asc"
echo 'deb [arch=amd64 signed-by=/usr/share/keyrings/google-chrome.asc] https://dl.google.com/linux/chrome/deb/ stable main' > "$r/etc/apt/sources.list.d/google-chrome.list"
curl -fsSL https://archive.kali.org/archive-keyring.gpg -o "$r/usr/share/keyrings/kali-archive-keyring.gpg"
echo 'deb [signed-by=/usr/share/keyrings/kali-archive-keyring.gpg] https://http.kali.org/kali kali-rolling main contrib non-free non-free-firmware' > "$r/etc/apt/sources.list.d/kali.list"
printf 'Package: *\nPin: release o=Kali\nPin-Priority: 50\n' > "$r/etc/apt/preferences.d/kali"
chroot "$r" apt-get update
chroot "$r" apt-get install -y --no-install-recommends linux-image-amd64 live-boot live-boot-initramfs-tools systemd-sysv dbus sudo locales network-manager iproute2 iputils-ping procps util-linux less nano curl wget ca-certificates openssl ufw lynis clamav yara cryptsetup gnupg google-chrome-stable dnsutils cloudflared pciutils python3 file kmod nmap tcpdump traceroute whois netcat-openbsd git vim zsh zsh-syntax-highlighting zsh-autosuggestions figlet
chroot "$r" apt-get install -y -t kali-rolling --no-install-recommends metasploit-framework sqlmap hydra john hashcat aircrack-ng nikto gobuster tshark seclists wordlists exploitdb enum4linux smbclient dnsenum whatweb wafw00f impacket-scripts netexec responder
chroot "$r" apt-get install -y -t kali-rolling --no-install-recommends kali-desktop-xfce lightdm xserver-xorg xfce4-terminal thunar mousepad ristretto firefox-esr network-manager-gnome kali-themes kali-wallpapers fonts-dejavu
chroot "$r" useradd -m -s /bin/zsh -G sudo nitin
echo 'nitin ALL=(ALL) NOPASSWD: ALL' > "$r/etc/sudoers.d/nitin"
echo nitin-os > "$r/etc/hostname"
printf '127.0.0.1 localhost\n127.0.1.1 nitin-os\n' > "$r/etc/hosts"
cat > "$r/etc/os-release" <<'EOF'
PRETTY_NAME="Nitin OS"
NAME="Nitin OS"
ID=nitin-os
ID_LIKE=debian
EOF
cat VERSION > "$r/etc/nitin-version"
printf '\nWelcome to Nitin OS by Nitin Saini\nRun nitin-help to see commands.\n\n' > "$r/etc/motd"
cat > "$r/home/nitin/.zshrc" <<'ZSHRC'
# Nitin OS terminal - Kali style
autoload -U colors && colors
PROMPT='%F{green}┌──(%F{blue}%n㉿%m%F{green})-[%F{white}%~%F{green}]'$'\n''%F{green}└─%F{blue}$%f '
RPROMPT='%F{yellow}[%*]%f'
HISTFILE=~/.zsh_history
HISTSIZE=5000
SAVEHIST=5000
setopt HIST_IGNORE_DUPS SHARE_HISTORY
alias ll='ls -la --color=auto'
alias ls='ls --color=auto'
alias grep='grep --color=auto'
source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh 2>/dev/null
source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh 2>/dev/null
figlet "Nitin OS" 2>/dev/null
echo "Welcome to Nitin OS by Nitin Saini"
echo "Run nitin-help to see commands."
ZSHRC
chroot "$r" chown nitin:nitin /home/nitin/.zshrc
install -m 755 commands/nitin-* "$r/usr/local/bin/"
install -m 755 install.sh "$r/usr/local/bin/nitin-install"
install -m 755 smoke "$r/usr/local/bin/nitin-smoke"
mkdir -p "$r/usr/share/backgrounds" "$r/etc/lightdm/lightdm.conf.d" "$r/home/nitin/Desktop" "$r/home/nitin/.config/xfce4/xfconf/xfce-perchannel-xml"
python3 generate-wallpaper.py "$r/usr/share/backgrounds/nitin-os.png"
cat > "$r/etc/lightdm/lightdm.conf.d/nitin-os.conf" <<'EOF'
[Seat:*]
autologin-user=nitin
autologin-user-timeout=0
user-session=xfce
EOF
cat > "$r/home/nitin/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-desktop.xml" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xfce4-desktop" version="1.0">
  <property name="backdrop" type="empty">
    <property name="screen0" type="empty">
      <property name="monitor0" type="empty">
        <property name="workspace0" type="empty">
          <property name="color-style" type="int" value="0"/>
          <property name="image-style" type="int" value="5"/>
          <property name="last-image" type="string" value="/usr/share/backgrounds/nitin-os.png"/>
        </property>
      </property>
      <property name="monitorVirtual-1" type="empty">
        <property name="workspace0" type="empty">
          <property name="color-style" type="int" value="0"/>
          <property name="image-style" type="int" value="5"/>
          <property name="last-image" type="string" value="/usr/share/backgrounds/nitin-os.png"/>
        </property>
      </property>
    </property>
  </property>
</channel>
EOF
cat > "$r/home/nitin/Desktop/nitin-help.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Nitin OS Commands
Exec=xfce4-terminal -e "bash -c 'nitin-help; exec zsh'"
Icon=utilities-terminal
Terminal=false
EOF
cat > "$r/home/nitin/Desktop/google-chrome.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Google Chrome
Exec=google-chrome-stable --no-sandbox
Icon=google-chrome
Terminal=false
EOF
chmod +x "$r/home/nitin/Desktop/"*.desktop
chroot "$r" chown -R nitin:nitin /home/nitin
chroot "$r" systemctl enable lightdm
mkdir -p "$r/etc/systemd/system/getty@tty1.service.d"
cat > "$r/etc/systemd/system/getty@tty1.service.d/autologin.conf" <<'EOF'
[Service]
ExecStart=
ExecStart=-/sbin/agetty --autologin nitin --noclear %I linux
EOF
cat > "$r/etc/systemd/system/nitin-smoke.service" <<'EOF'
[Unit]
After=multi-user.target
[Service]
Type=oneshot
ExecStart=/usr/local/bin/nitin-smoke
[Install]
WantedBy=multi-user.target
EOF
chroot "$r" systemctl mask serial-getty@ttyS0.service
chroot "$r" systemctl enable NetworkManager nitin-smoke
chroot "$r" update-initramfs -u -k all
chroot "$r" apt-get clean
rm -rf "$r/var/lib/apt/lists/"*
umount "$r"/{proc,dev,sys}
rm "$r/usr/sbin/policy-rc.d"
truncate -s0 "$r/etc/machine-id"
mkdir -p iso/boot/grub iso/live
kernel="$(ls -t "$r"/boot/vmlinuz-* | head -1)"
version="${kernel##*/vmlinuz-}"
cp "$kernel" iso/live/vmlinuz
cp "$r/boot/initrd.img-$version" iso/live/initrd
mksquashfs "$r" iso/live/filesystem.squashfs -comp zstd -noappend -no-progress
cat > iso/boot/grub/grub.cfg <<'EOF'
serial --unit=0 --speed=115200
terminal_output console serial
set timeout=2
menuentry "Nitin OS" {
  linux /live/vmlinuz boot=live console=tty0 console=ttyS0,115200
  initrd /live/initrd
}
EOF
grub-mkrescue -o Nitin-OS.iso iso
