#!/bin/bash

set -ouex pipefail

# Copy the contents of system_files/ of the git repo to /
cp -avf "/ctx/system_files"/. /

### Nix

# Create /nix mountpoint so the Determinate Nix installer can bind-mount to it
mkdir -p /nix

### Topgrade

# Hook system_files/usr/share/ublue-os/just/60-custom.just into ujust
sed -i 's|import "/usr/share/ublue-os/just/10-update.just"|import? "/usr/share/ublue-os/just/60-custom.just"\nimport "/usr/share/ublue-os/just/10-update.just"|' /usr/share/ublue-os/justfile
grep -q '60-custom.just' /usr/share/ublue-os/justfile

### Patched libinput

# Replace only the libinput packages the base image already has
mapfile -t INSTALLED < <(rpm -qa --qf '%{NAME} %{ARCH} %{SOURCERPM}\n' |
    awk '$2 == "x86_64" && $3 ~ /^libinput-[0-9]/ { print $1 }')
RPMS=()
for name in "${INSTALLED[@]}"; do
    RPMS+=(/rpms/"${name}"-[0-9]*.x86_64.rpm)
done
rpm -Uvh "${RPMS[@]}"
rpm -q libinput.x86_64 | grep -q '\.til'

### Packages

dnf5 -y config-manager setopt "terra.enabled=1" "terra-extras.enabled=1"

dnf5 install -y --refresh ghostty
dnf5 remove -y ptyxis

# VS Code
rpm --import https://packages.microsoft.com/keys/microsoft.asc
dnf5 -y config-manager addrepo --from-repofile=https://packages.microsoft.com/yumrepos/vscode/config.repo
dnf5 install -y code

### Services

systemctl enable podman.socket
