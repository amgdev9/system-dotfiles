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
HOST_DIR="hosts/$HOST"

pull_dir() {
    local src="$1"
    local sys_dst="$2"
    local host_dst="$3"

    [ -d "$src" ] || return

    if [ ! -d "$host_dst" ]; then
        mkdir -p "$(dirname "$sys_dst")"
        rm -rf "$sys_dst" && cp -rf "$src" "$sys_dst"
        return
    fi

    # Update existing host-specific files
    while IFS= read -r -d '' file; do
        local rel="${file#"$host_dst"/}"
        if [ -e "$src/$rel" ]; then
            cp -f "$src/$rel" "$file"
        fi
    done < <(find "$host_dst" -type f -print0)

    # Sync non-overridden files into system/
    mkdir -p "$sys_dst"
    while IFS= read -r -d '' file; do
        local rel="${file#"$sys_dst"/}"
        if [ ! -e "$src/$rel" ] && [ ! -e "$host_dst/$rel" ]; then
            rm -f "$file"
        fi
    done < <(find "$sys_dst" \( -type f -o -type l \) -print0)

    while IFS= read -r -d '' file; do
        local rel="${file#"$src"/}"
        if [ ! -e "$host_dst/$rel" ]; then
            mkdir -p "$sys_dst/$(dirname "$rel")"
            cp -af "$file" "$sys_dst/$rel"
        fi
    done < <(find "$src" \( -type f -o -type l \) -print0)
}

pull_file() {
    local src="$1"
    local sys_dst="$2"
    local host_dst="$3"

    if [ -f "$host_dst" ]; then
        cp -f "$src" "$host_dst"
    else
        mkdir -p "$(dirname "$sys_dst")"
        cp -f "$src" "$sys_dst"
    fi
}

pull_dir "$HOMEDIR/.config/alacritty" system/alacritty "$HOST_DIR/alacritty"
pull_dir "$HOMEDIR/.config/hypr" system/hypr "$HOST_DIR/hypr"
pull_dir "$HOMEDIR/.config/nvim" system/nvim "$HOST_DIR/nvim"
pull_dir "$HOMEDIR/.config/waybar" system/waybar "$HOST_DIR/waybar"
pull_dir "$HOMEDIR/.config/tmux" system/tmux "$HOST_DIR/tmux"
pull_dir "$HOMEDIR/.config/wofi" system/wofi "$HOST_DIR/wofi"
pull_dir "$HOMEDIR/.config/wireplumber" system/wireplumber "$HOST_DIR/wireplumber"
pull_dir "$HOMEDIR/Scripts" system/scripts "$HOST_DIR/scripts"

mkdir -p system/home
pull_file "$HOMEDIR/.bashrc" system/home/.bashrc "$HOST_DIR/home/.bashrc"
pull_file /root/.bashrc system/home/.bashrc_root "$HOST_DIR/home/.bashrc_root"
pull_file /root/.gitconfig system/home/.gitconfig_root "$HOST_DIR/home/.gitconfig_root"
pull_file "$HOMEDIR/.inputrc" system/home/.inputrc "$HOST_DIR/home/.inputrc"
pull_file "$HOMEDIR/.gitconfig" system/home/.gitconfig "$HOST_DIR/home/.gitconfig"
pull_file "$HOMEDIR/.bash_profile" system/home/.bash_profile "$HOST_DIR/home/.bash_profile"

mkdir -p system/root/opt system/root/etc
pull_dir /opt/aur system/root/opt/aur "$HOST_DIR/root/opt/aur"

pull_file /etc/sudoers system/root/etc/sudoers "$HOST_DIR/root/etc/sudoers"
pull_file /etc/locale.gen system/root/etc/locale.gen "$HOST_DIR/root/etc/locale.gen"
pull_file /etc/mkinitcpio.conf system/root/etc/mkinitcpio.conf "$HOST_DIR/root/etc/mkinitcpio.conf"
pull_file /etc/resolv.conf system/root/etc/resolv.conf "$HOST_DIR/root/etc/resolv.conf"
pull_file /etc/vconsole.conf system/root/etc/vconsole.conf "$HOST_DIR/root/etc/vconsole.conf"
pull_file /etc/pacman.conf system/root/etc/pacman.conf "$HOST_DIR/root/etc/pacman.conf"
pull_file /etc/locale.conf system/root/etc/locale.conf "$HOST_DIR/root/etc/locale.conf"

pull_dir /etc/brave/policies/managed system/root/etc/brave/policies/managed "$HOST_DIR/root/etc/brave/policies/managed"
pull_dir /etc/NetworkManager/conf.d system/root/etc/NetworkManager/conf.d "$HOST_DIR/root/etc/NetworkManager/conf.d"
pull_dir /etc/mkinitcpio.d system/root/etc/mkinitcpio.d "$HOST_DIR/root/etc/mkinitcpio.d"

pull_file /etc/profile.d/99-editor.sh system/root/etc/profile.d/99-editor.sh "$HOST_DIR/root/etc/profile.d/99-editor.sh"
pull_dir /etc/systemd/system/getty@tty1.service.d system/root/etc/systemd/system/getty@tty1.service.d "$HOST_DIR/root/etc/systemd/system/getty@tty1.service.d"

# Always pull host-specific files to hosts/$HOST
mkdir -p "$HOST_DIR/root/etc"
cp -f /etc/hostname "$HOST_DIR/root/etc/hostname"
rm -rf "$HOST_DIR/root/etc/cmdline.d" && mkdir -p "$HOST_DIR/root/etc/cmdline.d"
cp -rf /etc/cmdline.d/. "$HOST_DIR/root/etc/cmdline.d/"

echo "Pulled configs (host: $HOST)"
