#!/bin/bash
# Runs in a throwaway build stage: rebuilds Fedora's libinput source RPM, for
# exactly the version the base image ships, with our touchpad patches added.
set -ouex pipefail

VERSION="$(rpm -q libinput.x86_64 --qf '%{VERSION}')"
RELEASE="$(rpm -q libinput.x86_64 --qf '%{RELEASE}')"
DIST="$(rpm -E '%{dist}')"
TOP=/build

dnf5 install -y rpm-build git-core

# Koji keeps every build, unlike the updates repository which only has the latest.
curl -fL --retry 3 -o /build.src.rpm \
    "https://kojipkgs.fedoraproject.org/packages/libinput/${VERSION}/${RELEASE}/src/libinput-${VERSION}-${RELEASE}.src.rpm"
rpm -i --define "_topdir ${TOP}" /build.src.rpm

SPEC="${TOP}/SPECS/libinput.spec"
PATCHES=""
n=9000
for patch in /ctx/libinput/*.patch; do
    cp "${patch}" "${TOP}/SOURCES/"
    PATCHES+="Patch${n}: $(basename "${patch}")\n"
    n=$((n + 1))
done
sed -i "0,/^BuildRequires:/s//${PATCHES}&/" "${SPEC}"
sed -i 's/^%meson -Ddebug-gui=false/%meson -D3fg-drag-default=3fg -D3fg-drag-always-drag=true -Ddebug-gui=false/' "${SPEC}"

# Fail loudly if Fedora changes the spec in a way the edits above no longer match.
grep -q '^Patch9000:' "${SPEC}"
grep -q '3fg-drag-always-drag=true' "${SPEC}"

dnf5 builddep -y --define "_topdir ${TOP}" "${SPEC}"
rpmbuild -bb \
    --define "_topdir ${TOP}" \
    --define "dist ${DIST}.til" \
    --define "debug_package %{nil}" \
    "${SPEC}"

mkdir -p /out
cp "${TOP}"/RPMS/*/*.rpm /out/
