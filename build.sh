#!/bin/bash
set -euxo pipefail
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y debootstrap ca-certificates squashfs-tools grub-pc-bin grub-efi-amd64-bin grub-common mtools xorriso dosfstools curl
r=/tmp/rootfs
debootstrap --variant=minbase --include=ca-certificates trixie "$r" https://deb.debian.org/debian
mount -t proc proc "$r/proc"
mount --bind /dev "$r/dev"
mount -t sysfs sysfs "$r/sys"
printf '#!/bin/sh\nexit 101\n' > "$r/usr/sbin/policy-rc.d"
chmod +x "$r/usr/sbin/policy-rc.d"
echo 'deb https://security.debian.org/debian-security trixie-security main' >> "$r/etc/apt/sources.list"
curl -fsSL https://pkg.cloudflare.com/cloudflare-main.gpg -o "$r/usr/share/keyrings/cloudflare-main.gpg"
echo 'deb [signed-by=/usr/share/keyrings/cloudflare-main.gpg] https://pkg.cloudflare.com/cloudflared any main' > "$r/etc/apt/sources.list.d/cloudflared.list"
chroot "$r" apt-get update
curl -fsSL https://dl.google.com/linux/linux_signing_key.pub -o "$r/usr/share/keyrings/google-chrome.asc"
echo 'deb [arch=amd64 signed-by=/usr/share/keyrings/google-chrome.asc] https://dl.google.com/linux/chrome/deb/ stable main' > "$r/etc/apt/sources.list.d/google-chrome.list"
chroot "$r" apt-get update
chroot "$r" apt-get install -y --no-install-recommends linux-image-amd64 live-boot live-boot-initramfs-tools systemd-sysv dbus sudo locales network-manager iproute2 iputils-ping procps less nano curl wget openssl ufw lynis clamav yara cryptsetup gnupg google-chrome-stable dnsutils cloudflared pciutils python3 file kmod nmap tcpdump traceroute whois netcat-openbsd
chroot "$r" useradd -m -s /bin/bash -G sudo nitin
echo 'nitin ALL=(ALL) NOPASSWD: ALL' > "$r/etc/sudoers.d/nitin"
echo nitin-os > "$r/etc/hostname"
echo '127.0.1.1 nitin-os' >> "$r/etc/hosts"
echo 'Nitin OS | Nitin Saini | Run nitin-help to begin' > "$r/etc/motd"
sed -i 's/^PRETTY_NAME=.*/PRETTY_NAME="Nitin OS (Debian 13)"/' "$r/etc/os-release"
mkdir -p "$r/etc/systemd/system/getty@tty1.service.d"
printf '[Service]\nExecStart=\nExecStart=-/sbin/agetty --autologin nitin --noclear %%I linux\n' > "$r/etc/systemd/system/getty@tty1.service.d/login.conf"
echo "$VERSION" > "$r/etc/nitin-version"
install -m755 nitin "$r/usr/local/bin/nitin"
for name in $(bash nitin help); do ln -s nitin "$r/usr/local/bin/$name"; done
install -m755 smoke "$r/usr/local/bin/smoke"
cat > "$r/etc/systemd/system/nitin-test.service" <<'UNIT'
[Unit]
After=systemd-user-sessions.service
[Service]
Type=oneshot
ExecStart=/usr/local/bin/smoke
[Install]
WantedBy=multi-user.target
UNIT
chroot "$r" systemctl mask serial-getty@ttyS0.service
chroot "$r" systemctl enable nitin-test.service
chroot "$r" update-initramfs -u -k all
chroot "$r" apt-get clean
umount "$r"/{proc,dev,sys}
rm "$r/usr/sbin/policy-rc.d"
truncate -s0 "$r/etc/machine-id"
mkdir -p iso/{boot/grub,live}
cp "$r"/boot/vmlinuz-* iso/live/vmlinuz
cp "$r"/boot/initrd.img-* iso/live/initrd
mksquashfs "$r" iso/live/filesystem.squashfs -comp zstd -noappend -no-progress
cat > iso/boot/grub/grub.cfg <<'GRUB'
serial --unit=0 --speed=115200
terminal_output console serial
set timeout=2
menuentry "Nitin OS | Live amd64" {
 linux /live/vmlinuz boot=live console=tty0 console=ttyS0,115200
 initrd /live/initrd
}
GRUB
grub-mkrescue -o Nitin-OS.iso iso

