# mandalac for Omarchy — experimental plugin

This is an **experimental manual preview**, not an idle screensaver
replacement. The mandalac repository itself is the plugin: its root
`manifest.json` points to the service
in this directory. The service preserves the
canonical `mandala --shellsaver` renderer by running it in a bounded PTY and drawing
the resulting cell frames on one native Wayland layer surface per output.

## Docker compatibility gate

The required acceptance gate runs in a pinned Arch Linux container and needs no
Omarchy installation:

```sh
make test-omarchy-docker
```

It builds `mandalac` with warnings as errors, exercises the real PTY/frame bridge,
checks child-process cleanup and validates the plugin with the official Omarchy
validator pinned in `contrib/omarchy/Dockerfile`. The test
container runs under a minimal init/reaper, without network access, Linux
capabilities or a writable root filesystem.

## Installation contract

The plugin intentionally has no install hook and does not download or execute a
binary from the network. Install `mandala` into `PATH` from a trusted checkout,
then add the repository through Omarchy:

```sh
make
make install PREFIX="$HOME/.local"
command -v mandala
omarchy plugin add https://github.com/nekrasovp/mandalac.git --enable
```

`MANDALAC_BIN` can point at an explicit executable for development. If neither it
nor `mandala` resolves to an executable, startup fails before mapping the overlay
and `omarchy-shell mandalac status` reports the bridge error.

Remove the plugin with:

```sh
omarchy plugin remove io.github.nekrasovp.mandalac
```

The standalone `mandala` executable is intentionally left in place.

Start, inspect and stop the preview through the plugin IPC target:

```sh
omarchy-shell mandalac start
omarchy-shell mandalac status
omarchy-shell mandalac stop
```

Any keyboard or pointer input stops the preview.

## Deliberate boundary

The plugin does **not** take over Omarchy's idle service and does not replace or
terminate `/usr/lib/omarchy-screensaver/omarchy-screensaver`. Lock, wake,
inhibitors and idle deadlines remain entirely owned by Omarchy. Idle takeover
is outside this integration.
