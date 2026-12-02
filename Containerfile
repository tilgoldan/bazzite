# Allow build scripts to be referenced without being copied into the final image
FROM scratch AS ctx
COPY build_files /
COPY system_files /system_files

# Base Image
FROM ghcr.io/ublue-os/bazzite-gnome:stable AS base

# Compile the patched libinput RPMs; nothing else from this stage is kept
FROM base AS libinput
RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=cache,dst=/var/cache \
    --mount=type=cache,dst=/var/log \
    --mount=type=tmpfs,dst=/tmp \
    /ctx/libinput/build.sh

### MODIFICATIONS
## The kernel, its modules and the boot loader stay exactly as Bazzite ships them.
FROM base
RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=bind,from=libinput,source=/out,target=/rpms \
    --mount=type=cache,dst=/var/cache \
    --mount=type=cache,dst=/var/log \
    --mount=type=tmpfs,dst=/tmp \
    /ctx/build.sh

### LINTING
## Verify final image and contents are correct.
RUN bootc container lint
