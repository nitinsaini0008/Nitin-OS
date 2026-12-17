#!/bin/bash
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y curl ca-certificates gnupg
curl -fsSL https://archive.kali.org/archive-keyring.gpg -o /usr/share/keyrings/kali-archive-keyring.gpg
echo 'deb [signed-by=/usr/share/keyrings/kali-archive-keyring.gpg] https://http.kali.org/kali kali-rolling main contrib non-free non-free-firmware' > /etc/apt/sources.list.d/kali.list
apt-get update
apt-get install -y -t kali-rolling live-build git debootstrap squashfs-tools xorriso isolinux syslinux-common grub-pc-bin grub-efi-amd64-bin mtools dosfstools curl ca-certificates sudo file python3-pil fonts-dejavu rsync

# Test installer and cumulative update before building.
NITIN_SKIP_PACKAGES=1 bash install.sh
test "$(nitin-help | grep -c '^nitin-')" -ge 30
bash test-update.sh

# Real Kali live-build config, Xfce variant (same base as Kali Linux ISO).
rm -rf build-config
git clone --depth 1 https://gitlab.com/kalilinux/build-scripts/live-build-config.git build-config
cd build-config

# Extra packages on top of Kali defaults.
cat > kali-config/variant-xfce/package-lists/nitin.list.chroot <<'EOF'
linux-image-amd64
kali-archive-keyring
zsh-syntax-highlighting
zsh-autosuggestions
figlet
kdeconnect
ffmpeg
burpsuite
wireshark
gimp
code-oss
EOF

inc=kali-config/common/includes.chroot
mkdir -p "$inc/usr/local/bin" "$inc/etc/lightdm/lightdm.conf.d" \
  "$inc/etc/systemd/system" "$inc/usr/share/backgrounds" \
  "$inc/etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml" \
  "$inc/etc/skel/Desktop"

# Nitin OS commands and branding.
install -m 755 ../commands/nitin-* "$inc/usr/local/bin/"
install -m 755 ../install.sh "$inc/usr/local/bin/nitin-install"
install -m 755 ../smoke "$inc/usr/local/bin/nitin-smoke"
cp ../VERSION "$inc/etc/nitin-version"
echo nitin-os > "$inc/etc/hostname"
printf '\nWelcome to Nitin OS by Nitin Saini\nRun nitin-help to see commands.\n\n' > "$inc/etc/motd"
python3 ../generate-wallpaper.py "$inc/usr/share/backgrounds/nitin-os.png"
mkdir -p "$inc/etc/apt/trusted.gpg.d"
cp /usr/share/keyrings/kali-archive-keyring.gpg "$inc/etc/apt/trusted.gpg.d/kali-archive-keyring.gpg"

# GUI autologin as nitin.
cat > "$inc/etc/lightdm/lightdm.conf.d/nitin-os.conf" <<'EOF'
[Seat:*]
autologin-user=nitin
autologin-user-timeout=0
user-session=xfce
EOF

# Kali-style zsh terminal for the live user.
cat > "$inc/etc/skel/.zshrc" <<'ZSHRC'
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

# Wallpaper in Xfce.
cat > "$inc/etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-desktop.xml" <<'EOF'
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

cat > "$inc/etc/skel/Desktop/nitin-help.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Nitin OS Commands
Exec=xfce4-terminal -e "bash -c 'nitin-help; exec zsh'"
Icon=utilities-terminal
Terminal=false
EOF
cat > "$inc/etc/skel/Desktop/google-chrome.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Google Chrome
Exec=google-chrome-stable --no-sandbox
Icon=google-chrome
Terminal=false
EOF
chmod +x "$inc/etc/skel/Desktop/"*.desktop

# Boot test service (runs only in CI, see smoke script).
cat > "$inc/etc/systemd/system/nitin-smoke.service" <<'EOF'
[Unit]
After=multi-user.target
[Service]
Type=oneshot
ExecStart=/usr/local/bin/nitin-smoke
[Install]
WantedBy=multi-user.target
EOF

# Hook: Chrome, Cloudflared, user shell, services.
mkdir -p kali-config/common/hooks/normal
cat > kali-config/common/hooks/normal/9999-nitin-os.hook.chroot <<'EOF'
#!/bin/bash
set -e
export DEBIAN_FRONTEND=noninteractive
curl -fsSL https://dl.google.com/linux/linux_signing_key.pub -o /usr/share/keyrings/google-chrome.asc
echo 'deb [arch=amd64 signed-by=/usr/share/keyrings/google-chrome.asc] https://dl.google.com/linux/chrome/deb/ stable main' > /etc/apt/sources.list.d/google-chrome.list
curl -fsSL https://pkg.cloudflare.com/cloudflare-main.gpg -o /usr/share/keyrings/cloudflare-main.gpg
echo 'deb [signed-by=/usr/share/keyrings/cloudflare-main.gpg] https://pkg.cloudflare.com/cloudflared any main' > /etc/apt/sources.list.d/cloudflared.list
apt-get update
apt-get install -y --no-install-recommends google-chrome-stable cloudflared
systemctl enable nitin-smoke.service || true
systemctl mask serial-getty@ttyS0.service || true
EOF
chmod +x kali-config/common/hooks/normal/9999-nitin-os.hook.chroot

# Live user nitin + serial console for boot test.
grep -rl 'username=kali' kali-config/ 2>/dev/null | xargs -r sed -i 's/username=kali/username=nitin/g' || true
grep -rl 'boot=live' kali-config/common/bootloaders/ 2>/dev/null | xargs -r sed -i 's/boot=live/boot=live console=tty0 console=ttyS0,115200/g' || true

./build.sh --variant xfce

iso="$(ls -t images/*.iso | head -1)"
cp "$iso" ../Nitin-OS.iso
ls -lh ../Nitin-OS.iso
