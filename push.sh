#!/usr/bin/env bash

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$REPO_DIR" || exit 1

HOST="${1:-$(uname -n)}"

if [ -z "$HOST" ] || [ ! -d "hosts/$HOST" ]; then
    echo "Error: Unknown host '$HOST'"
    echo "Available hosts:"
    ls -1 hosts/
    exit 1
fi

HOMEDIR=/home/amg
mkdir -p "$HOMEDIR/.config"
mkdir -p /root/.config

rm -rf "$HOMEDIR/.config/alacritty" && cp -rf system/alacritty "$HOMEDIR/.config/alacritty"
rm -rf "$HOMEDIR/.config/hypr" && cp -rf system/hypr "$HOMEDIR/.config/hypr"
rm -rf "$HOMEDIR/.config/nvim" && cp -rf system/nvim "$HOMEDIR/.config/nvim"
rm -rf /root/.config/nvim && cp -rf system/nvim /root/.config/nvim
rm -rf "$HOMEDIR/.config/waybar" && cp -rf system/waybar "$HOMEDIR/.config/waybar"
rm -rf "$HOMEDIR/.config/tmux" && cp -rf system/tmux "$HOMEDIR/.config/tmux"
rm -rf "$HOMEDIR/.config/wofi" && cp -rf system/wofi "$HOMEDIR/.config/wofi"
rm -rf "$HOMEDIR/.config/wireplumber" && cp -rf system/wireplumber "$HOMEDIR/.config/wireplumber"
rm -rf "$HOMEDIR/Scripts" && mkdir -p "$HOMEDIR/Scripts" && cp -rf system/scripts/* "$HOMEDIR/Scripts/"

cp -f system/home/.bashrc "$HOMEDIR/.bashrc"
cp -f system/home/.bashrc_root /root/.bashrc
cp -f system/home/.inputrc "$HOMEDIR/.inputrc"
cp -f system/home/.inputrc /root/.inputrc
cp -f system/home/.bash_profile "$HOMEDIR/.bash_profile"
cp -f system/home/.bash_profile /root/.bash_profile
cp -f system/home/.gitconfig "$HOMEDIR/.gitconfig"
cp -f system/home/.gitconfig_root /root/.gitconfig

rm -rf /opt/aur && cp -rf system/root/opt/aur /opt

cp -f system/root/etc/locale.gen /etc
cp -f system/root/etc/sudoers /etc
cp -f system/root/etc/mkinitcpio.conf /etc
chattr -i /etc/resolv.conf 2>/dev/null || true
cp -f system/root/etc/resolv.conf /etc
chattr +i /etc/resolv.conf 2>/dev/null || true
cp -f system/root/etc/vconsole.conf /etc
cp -f system/root/etc/pacman.conf /etc
cp -f system/root/etc/locale.conf /etc

mkdir -p /etc/brave/policies
rm -rf /etc/brave/policies/managed && cp -rf system/root/etc/brave/policies/managed /etc/brave/policies

mkdir -p /etc/NetworkManager
rm -rf /etc/NetworkManager/conf.d && cp -rf system/root/etc/NetworkManager/conf.d /etc/NetworkManager

rm -rf /etc/mkinitcpio.d && cp -rf system/root/etc/mkinitcpio.d /etc

mkdir -p /etc/profile.d
cp -f system/root/etc/profile.d/99-editor.sh /etc/profile.d

mkdir -p /etc/systemd/system

rm -rf /etc/systemd/system/getty@tty1.service.d && cp -rf system/root/etc/systemd/system/getty@tty1.service.d /etc/systemd/system

# Apply host-specific overrides
HOST_DIR="hosts/$HOST"

for dir in alacritty hypr nvim waybar tmux wofi wireplumber; do
    if [ -d "$HOST_DIR/$dir" ]; then
        cp -rf "$HOST_DIR/$dir/." "$HOMEDIR/.config/$dir/"
    fi
done
if [ -d "$HOST_DIR/nvim" ]; then
    cp -rf "$HOST_DIR/nvim/." /root/.config/nvim/
fi
if [ -d "$HOST_DIR/scripts" ]; then
    cp -rf "$HOST_DIR/scripts/." "$HOMEDIR/Scripts/"
fi

if [ -d "$HOST_DIR/home" ]; then
    [ -f "$HOST_DIR/home/.bashrc" ] && cp -f "$HOST_DIR/home/.bashrc" "$HOMEDIR/.bashrc"
    [ -f "$HOST_DIR/home/.bashrc_root" ] && cp -f "$HOST_DIR/home/.bashrc_root" /root/.bashrc
    if [ -f "$HOST_DIR/home/.inputrc" ]; then
        cp -f "$HOST_DIR/home/.inputrc" "$HOMEDIR/.inputrc"
        cp -f "$HOST_DIR/home/.inputrc" /root/.inputrc
    fi
    if [ -f "$HOST_DIR/home/.bash_profile" ]; then
        cp -f "$HOST_DIR/home/.bash_profile" "$HOMEDIR/.bash_profile"
        cp -f "$HOST_DIR/home/.bash_profile" /root/.bash_profile
    fi
    [ -f "$HOST_DIR/home/.gitconfig" ] && cp -f "$HOST_DIR/home/.gitconfig" "$HOMEDIR/.gitconfig"
    [ -f "$HOST_DIR/home/.gitconfig_root" ] && cp -f "$HOST_DIR/home/.gitconfig_root" /root/.gitconfig
fi

if [ -d "$HOST_DIR/root/etc/cmdline.d" ]; then
    rm -rf /etc/cmdline.d && cp -rf "$HOST_DIR/root/etc/cmdline.d" /etc
fi

if [ -d "$HOST_DIR/root" ]; then
    if [ -f "$HOST_DIR/root/etc/resolv.conf" ]; then
        chattr -i /etc/resolv.conf 2>/dev/null || true
    fi
    cp -rf "$HOST_DIR/root/." /
    if [ -f "$HOST_DIR/root/etc/resolv.conf" ]; then
        chattr +i /etc/resolv.conf 2>/dev/null || true
    fi
fi

chown -R amg:amg "$HOMEDIR/.config" "$HOMEDIR/.bashrc" "$HOMEDIR/.bash_profile" "$HOMEDIR/.inputrc" "$HOMEDIR/Scripts" "$HOMEDIR/.gitconfig"
chown -R amg:amg /opt/aur

echo "Done (host: $HOST), reboot is recommended"
