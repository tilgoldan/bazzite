# bazzite

Personal image based on `ghcr.io/ublue-os/bazzite-gnome:stable`.

## Changes on top of Bazzite

- libinput rebuilt from Fedora's source RPM with the touchpad patches in
  `build_files/libinput/` (3/4-finger dragging and gesture fixes)
- Ghostty instead of Ptyxis
- VS Code
- `/nix` mount point for the Nix installer
- custom `ujust update` recipe using topgrade
- Podman socket enabled

The kernel, kernel modules and boot loader are not modified.

## Layout

Based on [ublue-os/image-template](https://github.com/ublue-os/image-template).
Files under `system_files/` are copied to `/`, and image metadata is set in
`image-template.env`. To pull in template changes:

```bash
git fetch upstream && git merge upstream/main
```

## Use

On a Bazzite (or other bootc) system:

```bash
sudo bootc switch ghcr.io/tilgoldan/bazzite:latest
```

GitHub Actions builds the image on pushes to `main` and daily. It needs the
`SIGNING_SECRET` repository secret (the private half of `cosign.pub`).

Local build:

```bash
just build
```

## When a build fails in the libinput stage

A new libinput release can make a patch stop applying. Rebase the patches in
`build_files/libinput/` onto the new upstream tag and export them again with
`git format-patch`.
