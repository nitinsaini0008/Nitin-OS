#!/bin/bash
set -euo pipefail
trap 'echo "::error::build failed at line $LINENO"; df -h / /tmp 2>/dev/null; du -sh /tmp/rootfs iso Nitin-OS.iso 2>/dev/null; true' ERR
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y curl ca-certificates gnupg debootstrap squashfs-tools grub-pc-bin grub-efi-amd64-bin grub-common mtools xorriso dosfstools sudo file python3-pil fonts-dejavu

mkdir -p wallpapers && python3 generate-wallpapers.py wallpapers
NITIN_SKIP_PACKAGES=1 bash install.sh
test "$(nitin-help | grep -c '^nitin-')" -ge 30
bash test-update.sh

curl -fsSL https://archive.kali.org/archive-keyring.gpg -o /usr/share/keyrings/kali-archive-keyring.gpg
ln -sf sid /usr/share/debootstrap/scripts/kali-rolling
r=/tmp/rootfs
rm -rf "$r" iso
debootstrap --arch=amd64 --components=main,contrib,non-free,non-free-firmware --keyring=/usr/share/keyrings/kali-archive-keyring.gpg kali-rolling "$r" https://http.kali.org/kali
mount -t proc proc "$r/proc"
mount --bind /dev "$r/dev"
mount -t sysfs sysfs "$r/sys"
printf '#!/bin/sh\nexit 101\n' > "$r/usr/sbin/policy-rc.d"
chmod +x "$r/usr/sbin/policy-rc.d"
echo 'deb https://http.kali.org/kali kali-rolling main contrib non-free non-free-firmware' > "$r/etc/apt/sources.list"
curl -fsSL https://dl.google.com/linux/linux_signing_key.pub -o "$r/usr/share/keyrings/google-chrome.asc"
echo 'deb [arch=amd64 signed-by=/usr/share/keyrings/google-chrome.asc] https://dl.google.com/linux/chrome/deb/ stable main' > "$r/etc/apt/sources.list.d/google-chrome.list"
curl -fsSL https://pkg.cloudflare.com/cloudflare-main.gpg -o "$r/usr/share/keyrings/cloudflare-main.gpg"
echo 'deb [signed-by=/usr/share/keyrings/cloudflare-main.gpg] https://pkg.cloudflare.com/cloudflared any main' > "$r/etc/apt/sources.list.d/cloudflared.list"
chroot "$r" apt-get update
# Real Kali defaults: core, Xfce desktop, default tools, live system.
chroot "$r" apt-get install -y --no-install-recommends linux-image-amd64 live-boot live-boot-initramfs-tools systemd-sysv kali-linux-core kali-desktop-xfce kali-linux-default kali-desktop-live lightdm lightdm-gtk-greeter greybird-gtk-theme fonts-cantarell tor xserver-xorg xserver-xorg-video-all xserver-xorg-input-all xserver-xorg-input-libinput xserver-xorg-input-evdev x11-xkb-utils kbd console-setup keyboard-configuration onboard xinit dbus-x11 mesa-utils plymouth plymouth-themes xfce4-terminal qterminal open-vm-tools open-vm-tools-desktop firmware-linux firmware-realtek firmware-iwlwifi firmware-atheros firmware-misc-nonfree bluez pipewire pipewire-pulse wireplumber usbutils pciutils network-manager wpasupplicant amass theharvester ffuf sleuthkit foremost binwalk libimage-exiftool-perl suricata snort yara fail2ban auditd openvpn wireguard mtr-tiny iperf3 ethtool net-tools gcc g++ make git nodejs npm sqlite3 vim nano evince file-roller galculator xfce4-screenshooter gparted vlc zenity ufw openssh-server mousepad thunar ristretto wordlists
chroot "$r" apt-get clean
chroot "$r" apt-get install -y --no-install-recommends google-chrome-stable cloudflared kdeconnect ffmpeg burpsuite wireshark aircrack-ng john hydra sqlmap nikto gobuster metasploit-framework gimp code-oss zsh-syntax-highlighting zsh-autosuggestions figlet
# Bigger, fuller system (user asked 5-6 GB class ISO, more content):
# full Kali large toolset + SecLists + ExploitDB, all inbuilt, no git clone.
chroot "$r" apt-get clean
df -h / /tmp 2>/dev/null || true
chroot "$r" apt-get install -y --no-install-recommends kali-linux-large seclists
chroot "$r" apt-get clean
df -h / /tmp 2>/dev/null || true
du -sh "$r" 2>/dev/null || true
chroot "$r" useradd -m -s /bin/zsh -G sudo,audio,video,plugdev,netdev,input nitin || true
# Greeter X server must be able to read input devices (VMware PS/2 + USB HID).
chroot "$r" usermod -aG input,video lightdm || true
echo 'nitin ALL=(ALL) NOPASSWD: ALL' > "$r/etc/sudoers.d/nitin"
echo 'nitin:nitin' | chroot "$r" chpasswd
echo nitinos > "$r/etc/hostname"
printf '127.0.0.1 localhost\n127.0.1.1 nitinos\n' > "$r/etc/hosts"
cat > "$r/etc/os-release" <<'EOF'
PRETTY_NAME="Nitin OS 1.0"
NAME="Nitin OS"
VERSION_ID="1.0"
VERSION="1.0"
ID=nitinos
ID_LIKE=debian
HOME_URL="https://github.com/nitinsaini0008/Nitin-OS"
EOF
printf 'Nitin OS 1.0 \n \l
' > "$r/etc/issue"
cp VERSION "$r/etc/nitin-version"
printf '\nWelcome to Nitin OS by Nitin Saini\nRun nitin-help to see commands.\n\n' > "$r/etc/motd"
install -m 755 commands/nitin commands/nitin-* "$r/usr/local/bin/"
install -m 755 install.sh "$r/usr/local/bin/nitin-install"
install -m 755 smoke "$r/usr/local/bin/nitin-smoke"
mkdir -p "$r/usr/share/backgrounds" "$r/etc/lightdm/lightdm.conf.d" "$r/home/nitin/Desktop" "$r/home/nitin/.config/xfce4/xfconf/xfce-perchannel-xml" "$r/etc/systemd/system/getty@tty1.service.d"
mkdir -p "$r/usr/share/backgrounds/nitin-os"
python3 generate-wallpapers.py "$r/usr/share/backgrounds/nitin-os"
mkdir -p wallpapers && python3 generate-wallpapers.py wallpapers
cp "$r/usr/share/backgrounds/nitin-os/01-nitin-os-cyan.png" "$r/usr/share/backgrounds/nitin-os.png"
python3 generate-logo.py "$r/usr/share/backgrounds/nitin-os-logo.png"
cat > "$r/etc/lightdm/lightdm.conf.d/nitin-os.conf" <<'EOF'
[Seat:*]
user-session=xfce
greeter-hide-users=false
minimum-vt=7
greeter-setup-script=/usr/local/bin/nitin-greeter-setup
display-setup-script=/usr/local/bin/nitin-greeter-setup
EOF
# Reset X keyboard mapping/repeat before greeter + session. Fixes dead
# keyboard at login when Plymouth/VT switch leaves X keyboard state broken
# (mouse worked, typing did not — seen in VMware, QEMU timing hid it).
cat > "$r/usr/local/bin/nitin-greeter-setup" <<'EOF'
#!/bin/sh
export DISPLAY="${DISPLAY:-:0}"
setxkbmap -layout us -option '' 2>/dev/null || true
xset r on 2>/dev/null || true
xset s off -dpms 2>/dev/null || true
exit 0
EOF
chmod 755 "$r/usr/local/bin/nitin-greeter-setup"
# Explicit X input classes: libinput for every keyboard (PS/2 atkbd and
# USB HID both appear as evdev), US layout, repeat on.
mkdir -p "$r/etc/X11/xorg.conf.d"
cat > "$r/etc/X11/xorg.conf.d/10-nitin-input.conf" <<'EOF'
Section "InputClass"
    Identifier "Nitin keyboard"
    MatchIsKeyboard "on"
    Driver "libinput"
    Option "XkbLayout" "us"
    Option "XkbModel" "pc105"
EndSection
Section "InputClass"
    Identifier "Nitin pointer"
    MatchIsPointer "on"
    Driver "libinput"
EndSection
Section "ServerFlags"
    Option "AutoAddDevices" "true"
    Option "AutoEnableDevices" "true"
EndSection
EOF
cat > "$r/etc/default/keyboard" <<'EOF'
XKBMODEL="pc105"
XKBLAYOUT="us"
XKBVARIANT=""
XKBOPTIONS=""
BACKSPACE="guess"
EOF
# Keyboard drivers must be in initramfs, not loaded late by udev coldplug:
# VMware presents PS/2 (i8042/atkbd) and USB HID; QEMU test passed without
# this, VMware login keyboard was dead.
mkdir -p "$r/etc/initramfs-tools"
cat >> "$r/etc/initramfs-tools/modules" <<'EOF'
i8042
atkbd
libps2
serio
usbhid
hid_generic
hid
xhci_pci
ehci_pci
ohci_pci
uhci_hcd
EOF
sed -i 's/^MODULES=.*/MODULES=most/' "$r/etc/initramfs-tools/initramfs.conf" 2>/dev/null || true
grep -q '^MODULES=' "$r/etc/initramfs-tools/initramfs.conf" || echo 'MODULES=most' >> "$r/etc/initramfs-tools/initramfs.conf"
# Installed systems get the same keyboard/boot params via GRUB drop-in.
mkdir -p "$r/etc/default/grub.d"
cat > "$r/etc/default/grub.d/99-nitin.cfg" <<'EOF'
GRUB_CMDLINE_LINUX_DEFAULT="quiet splash loglevel=3 systemd.show_status=false console=tty0 i8042.reset i8042.nomux i8042.nopnp i8042.dumbkbd"
GRUB_TIMEOUT=1
EOF
cat > "$r/home/nitin/.zshrc" <<'ZSHRC'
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
autoload -Uz compinit && compinit
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
typeset -A ZSH_HIGHLIGHT_STYLES
ZSH_HIGHLIGHT_STYLES[path]='fg=cyan,bold'
ZSH_HIGHLIGHT_STYLES[path_prefix]='fg=cyan,bold'
ZSH_HIGHLIGHT_STYLES[default]='none'
source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh 2>/dev/null
source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh 2>/dev/null
print -P '%F{cyan}'; figlet "Nitin OS" 2>/dev/null; print -P '%f'
echo "Welcome to Nitin OS by Nitin Saini"
echo "Run nitin-help to see commands."
ZSHRC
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
cat > "$r/home/nitin/Desktop/whatsapp.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=WhatsApp
Exec=google-chrome-stable --no-sandbox --app=https://web.whatsapp.com
Icon=whatsapp
Terminal=false
EOF
cat > "$r/home/nitin/Desktop/youtube.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=YouTube
Exec=google-chrome-stable --no-sandbox --app=https://www.youtube.com
Icon=youtube
Terminal=false
EOF
cat > "$r/home/nitin/Desktop/vlc.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=VLC Video Player
Exec=vlc
Icon=vlc
Terminal=false
EOF
cat > "$r/home/nitin/Desktop/telegram.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Telegram
Exec=google-chrome-stable --no-sandbox --app=https://web.telegram.org
Icon=telegram
Terminal=false
EOF
cat > "$r/home/nitin/Desktop/spotify.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Spotify
Exec=google-chrome-stable --no-sandbox --app=https://open.spotify.com
Icon=spotify
Terminal=false
EOF
cat > "$r/home/nitin/Desktop/files.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Files
Exec=thunar
Icon=system-file-manager
Terminal=false
EOF
cat > "$r/home/nitin/Desktop/terminal.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Terminal
Exec=xfce4-terminal
Icon=utilities-terminal
Terminal=false
EOF
cat > "$r/home/nitin/Desktop/vscode.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=VS Code
Exec=code-oss
Icon=code-oss
Terminal=false
EOF
cat > "$r/home/nitin/Desktop/muse.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Muse
Exec=google-chrome-stable --no-sandbox --app=https://muse.ai
Icon=google-chrome
Terminal=false
EOF
cat > "$r/home/nitin/Desktop/burp.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Burp Suite
Exec=burpsuite
Icon=burpsuite
Terminal=false
EOF
cat > "$r/home/nitin/Desktop/wireshark.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Wireshark
Exec=wireshark
Icon=wireshark
Terminal=false
EOF
cat > "$r/home/nitin/Desktop/metasploit.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Metasploit
Exec=xfce4-terminal -e msfconsole
Icon=metasploit-framework
Terminal=false
EOF
cat > "$r/home/nitin/Desktop/aircrack.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Aircrack-ng
Exec=xfce4-terminal -e "bash -c 'aircrack-ng --help; exec zsh'"
Icon=aircrack-ng
Terminal=false
EOF
cat > "$r/home/nitin/Desktop/nmap.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Nmap Scan
Exec=xfce4-terminal -e "bash -c 'nitin-scan; exec zsh'"
Icon=nmap
Terminal=false
EOF
cat > "$r/home/nitin/Desktop/report.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Report Maker
Exec=xfce4-terminal -e nitin-report
Icon=document-new
Terminal=false
EOF
cat > "$r/home/nitin/Desktop/siem.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Nitin SIEM
Exec=xfce4-terminal -e "bash -c 'nitin-siem; exec zsh'"
Icon=utilities-system-monitor
Terminal=false
EOF
mkdir -p "$r/etc/skel/Desktop" && cp "$r/home/nitin/Desktop/"*.desktop "$r/etc/skel/Desktop/"
chmod +x "$r/home/nitin/Desktop/"*.desktop "$r/etc/skel/Desktop/"*.desktop
# No getty on tty1: LightDM owns the graphical login. A competing autologin
# getty stole keyboard focus intermittently (mouse worked, typing did not).
rm -rf "$r/etc/systemd/system/getty@tty1.service.d"
chroot "$r" systemctl mask getty@tty1.service || true
# Boot must not wait on network-online (long systemd text / slow login).
chroot "$r" systemctl mask NetworkManager-wait-online.service systemd-networkd-wait-online.service || true
cat > "$r/etc/systemd/system/nitin-smoke.service" <<'EOF'
[Unit]
After=multi-user.target
[Service]
Type=oneshot
ExecStart=/usr/local/bin/nitin-smoke
[Install]
WantedBy=multi-user.target
EOF
if [ -d "$r/usr/share/kali-defaults/xfce4" ]; then mkdir -p "$r/home/nitin/.config"; cp -r "$r/usr/share/kali-defaults/xfce4" "$r/home/nitin/.config/" || true; fi
chroot "$r" chown -R nitin:nitin /home/nitin
chroot "$r" systemctl mask serial-getty@ttyS0.service || true
mkdir -p "$r/etc/lightdm/lightdm-gtk-greeter.conf.d"
# lightdm-gtk-greeter loads the MAIN conf LAST, so it overrides conf.d
# drop-ins. kali-themes postinst wrote a Kali main conf; replace it (and
# keep the drop-in identical) or login shows Kali branding.
cat > "$r/etc/lightdm/lightdm-gtk-greeter.conf" <<'EOF'
[greeter]
background=/usr/share/backgrounds/nitin-os.png
user-background=false
theme-name=Greybird-dark
icon-theme-name=Flat-Remix-Blue-Dark
font-name=Cantarell 11
default-user-image=/usr/share/backgrounds/nitin-os-logo.png
position=50%,center 50%,center
indicators=~host;~spacer;~session;~layout;~a11y;~clock;~power;
clock-format=%d %b, %H:%M
screensaver-timeout=0
EOF
cp "$r/etc/lightdm/lightdm-gtk-greeter.conf" "$r/etc/lightdm/lightdm-gtk-greeter.conf.d/99-nitin.conf"
# Avatar at every source: .face (user/skel/root) + AccountsService.
for d in home/nitin etc/skel root; do
  install -m 644 "$r/usr/share/backgrounds/nitin-os-logo.png" "$r/$d/.face"
  ln -sf .face "$r/$d/.face.icon"
done
chroot "$r" chown nitin:nitin /home/nitin/.face /home/nitin/.face.icon || true
mkdir -p "$r/var/lib/AccountsService/users" "$r/var/lib/AccountsService/icons"
install -m 644 "$r/usr/share/backgrounds/nitin-os-logo.png" "$r/var/lib/AccountsService/icons/nitin"
cat > "$r/var/lib/AccountsService/users/nitin" <<'EOF'
[User]
Session=xfce
Icon=/var/lib/AccountsService/icons/nitin
BackgroundFile=/usr/share/backgrounds/nitin-os.png
SystemAccount=false
EOF
# System desktop default: first paint / other monitors must be Nitin too.
if [ -f "$r/etc/xdg/xfce4/xfconf/xfce-perchannel-xml/xfce4-desktop.xml" ]; then
  sed -i 's|/usr/share/backgrounds/kali-16x9/default|/usr/share/backgrounds/nitin-os.png|g; s|/usr/share/backgrounds/kali/[^"<]*|/usr/share/backgrounds/nitin-os.png|g' "$r/etc/xdg/xfce4/xfconf/xfce-perchannel-xml/xfce4-desktop.xml"
fi
# Internet/DNS must work on first boot (VMware/QEMU NAT, cable, WiFi).
# Root cause of dead DNS: resolv.conf was left EMPTY and nothing was
# guaranteed to fill it (Kali NM defaults + ifupdown unmanaged). Fix all
# layers: NM explicitly manages DNS into /etc/resolv.conf (rc-manager=file),
# ifupdown interfaces are NM-managed, no competing ifupdown eth config,
# and resolv.conf is seeded with public DNS as fallback until DHCP DNS
# replaces it. No build-host resolver leak.
rm -f "$r/etc/resolv.conf"
printf 'nameserver 1.1.1.1\nnameserver 8.8.8.8\n' > "$r/etc/resolv.conf"
chmod 644 "$r/etc/resolv.conf"
mkdir -p "$r/etc/NetworkManager/conf.d"
cat > "$r/etc/NetworkManager/conf.d/99-nitin.conf" <<'EOF'
[main]
dns=default
rc-manager=file
[ifupdown]
managed=true
[device]
wifi.scan-rand-mac-address=no
EOF
printf 'auto lo\niface lo inet loopback\n' > "$r/etc/network/interfaces"
install -d -m 700 "$r/etc/NetworkManager/system-connections"
cat > "$r/etc/NetworkManager/system-connections/nitin-wired.nmconnection" <<'EOF'
[connection]
id=Nitin Wired
type=ethernet
autoconnect=true
[ethernet]
[ipv4]
method=auto
ignore-auto-dns=false
dns=1.1.1.1;8.8.8.8;
[ipv6]
method=auto
ignore-auto-dns=false
EOF
chmod 600 "$r/etc/NetworkManager/system-connections/nitin-wired.nmconnection"
chroot "$r" systemctl enable lightdm NetworkManager bluetooth nitin-smoke || true
chroot "$r" systemctl enable open-vm-tools.service || true
chroot "$r" systemctl enable vmtoolsd.service || true
# Fast boot: heavy security/network daemons must not delay login. They stay
# installed and startable on demand (nitin-siem / systemctl start), just not
# at boot. Snort/Suricata/Tor at boot cost most of the ~1 minute to login.
for svc in snort suricata tor fail2ban auditd ssh openssh-server ModemManager cups avahi-daemon cloudflared kdeconnect postgresql redis-server docker containerd mariadb mysql; do
  chroot "$r" systemctl disable "$svc" 2>/dev/null || true
done
chroot "$r" systemctl mask systemd-udev-settle.service plymouth-quit-wait.service apt-daily.service apt-daily-upgrade.service apt-daily.timer apt-daily-upgrade.timer man-db.timer e2scrub_reap.service || true
chroot "$r" systemctl set-default graphical.target || true
ln -sf /lib/systemd/system/lightdm.service "$r/etc/systemd/system/display-manager.service"
mkdir -p "$r/usr/share/plymouth/themes/nitin-os"
cat > "$r/usr/share/plymouth/themes/nitin-os/nitin-os.plymouth" <<'EOF'
[Plymouth Theme]
Name=Nitin OS
Description=Nitin OS boot animation
ModuleName=script
[script]
ImageDir=/usr/share/plymouth/themes/nitin-os
ScriptFile=/usr/share/plymouth/themes/nitin-os/nitin-os.script
EOF
cat > "$r/usr/share/plymouth/themes/nitin-os/nitin-os.script" <<'EOF'
Window.SetBackgroundTopColor(0.02, 0.05, 0.10);
Window.SetBackgroundBottomColor(0.05, 0.02, 0.12);
logo.image = Image.Text("NITIN OS", 0.2, 0.9, 1.0, 1, "Sans Bold 48");
logo.sprite = Sprite(logo.image);
logo.sprite.SetX(Window.GetWidth() / 2 - logo.image.GetWidth() / 2);
logo.sprite.SetY(Window.GetHeight() / 2 - logo.image.GetHeight() / 2);
sub.image = Image.Text("by Nitin Saini", 0.8, 0.8, 0.9, 1, "Sans 16");
sub.sprite = Sprite(sub.image);
sub.sprite.SetX(Window.GetWidth() / 2 - sub.image.GetWidth() / 2);
sub.sprite.SetY(Window.GetHeight() / 2 + 50);
fun progress_callback(duration, progress) {
  logo.sprite.SetOpacity(0.3 + progress * 0.7);
}
Plymouth.SetBootProgressFunction(progress_callback);
EOF
chroot "$r" plymouth-set-default-theme nitin-os || true
chroot "$r" update-initramfs -u -k all
chroot "$r" apt-get clean
rm -rf "$r/var/lib/apt/lists/"* "$r/var/cache/apt/"*.bin
# Trim bulk that does not affect tools: docs, man pages, non-English locales.
# Keeps the bigger ISO buildable within CI disk limits.
rm -rf "$r/usr/share/doc" "$r/usr/share/man" "$r/usr/share/info" "$r/usr/share/gtk-doc"
find "$r/usr/share/locale" -mindepth 1 -maxdepth 1 ! -name 'en*' ! -name 'locale.alias' -exec rm -rf {} + 2>/dev/null || true
df -h / /tmp 2>/dev/null || true
du -sh "$r" 2>/dev/null || true
umount "$r"/{proc,dev,sys}
rm "$r/usr/sbin/policy-rc.d"
truncate -s0 "$r/etc/machine-id"
mkdir -p iso/boot/grub iso/live
kernel="$(ls -t "$r"/boot/vmlinuz-* | head -1)"
version="${kernel##*/vmlinuz-}"
cp "$kernel" iso/live/vmlinuz
cp "$r/boot/initrd.img-$version" iso/live/initrd
# WiFi cracking wordlist: real rockyou (lakhon passwords), ready to use.
if [ -f "$r/usr/share/wordlists/rockyou.txt.gz" ] && [ ! -f "$r/usr/share/wordlists/rockyou.txt" ]; then chroot "$r" gzip -dk /usr/share/wordlists/rockyou.txt.gz || true; fi
test -s "$r/usr/share/wordlists/rockyou.txt"
# Branding asserts: fail the build rather than ship Kali login again.
test -d "$r/usr/share/themes/Greybird-dark"
grep -q '^background=/usr/share/backgrounds/nitin-os.png' "$r/etc/lightdm/lightdm-gtk-greeter.conf"
! grep -qi 'kali' "$r/etc/lightdm/lightdm-gtk-greeter.conf"
! grep -q 'us-west-2' "$r/etc/resolv.conf"
grep -q '^nameserver ' "$r/etc/resolv.conf"
grep -q '^rc-manager=file' "$r/etc/NetworkManager/conf.d/99-nitin.conf"
grep -q '^managed=true' "$r/etc/NetworkManager/conf.d/99-nitin.conf"
test -f "$r/var/lib/AccountsService/icons/nitin"
# Keyboard asserts: fail build rather than ship dead VMware login keyboard.
test -f "$r/usr/lib/xorg/modules/input/libinput_drv.so"
test -f "$r/usr/lib/xorg/modules/input/evdev_drv.so"
test -x "$r/usr/local/bin/nitin-greeter-setup"
grep -q '^greeter-setup-script=' "$r/etc/lightdm/lightdm.conf.d/nitin-os.conf"
grep -qx 'atkbd' "$r/etc/initramfs-tools/modules"
grep -qx 'usbhid' "$r/etc/initramfs-tools/modules"
chroot "$r" dpkg -s xserver-xorg-input-libinput open-vm-tools onboard >/dev/null
# Light zstd compression: bigger ISO, much faster decompress in a VM =
# faster power-on to login (user asked less compression, more content).
mksquashfs "$r" iso/live/filesystem.squashfs -comp zstd -Xcompression-level 15 -b 1M -noappend -no-progress
ls -lh iso/live/filesystem.squashfs
# Free the rootfs before ISO creation: CI disk is limited with the large toolset.
rm -rf "$r"
python3 generate-wallpaper.py iso/boot/grub/background.png
cat > iso/boot/grub/grub.cfg <<'GRUB'
insmod png
background_image /boot/grub/background.png
set menu_color_normal=white/black
set menu_color_highlight=black/cyan
set timeout=1
menuentry "Nitin OS - Live" {
  linux /live/vmlinuz boot=live components hostname=nitinos username=nitin quiet splash loglevel=3 systemd.show_status=false rd.udev.log_level=3 vt.global_cursor_default=0 plymouth.ignore-serial-consoles console=tty0 i8042.reset i8042.nomux i8042.nopnp i8042.dumbkbd
  initrd /live/initrd
}
menuentry "Nitin OS - Live (safe graphics)" {
  linux /live/vmlinuz boot=live components hostname=nitinos username=nitin nomodeset console=tty0 i8042.reset i8042.nomux i8042.nopnp i8042.dumbkbd
  initrd /live/initrd
}
GRUB
echo "::notice::squashfs bytes $(stat -c%s iso/live/filesystem.squashfs) disk free $(df -B1 --output=avail / | tail -1)"
grub-mkrescue -o Nitin-OS.iso iso -- -iso-level 3
ls -lh Nitin-OS.iso
df -h / /tmp 2>/dev/null || true
