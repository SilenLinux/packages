# packages

SPKBUILD recipes for Silen 2.0.

Status: draft. There are two example recipes. `spk build` doesn't work yet, so
nothing has been built in CI and no binaries exist.

## Layout

```text
packages/
├── core/       base system and libraries
├── extra/      extra userland packages
├── desktop/    COSMIC and desktop packages (empty)
├── docs/       SPKBUILD draft
├── CHANNELS.md testing and stable
└── README.md
```

## Examples

- `extra/hello`: GNU Hello. Checksum verified 2026-12-10. Not built in CI.
- `core/zlib`: zlib. Checksum verified 2026-12-10. Not built in CI.

The checksums come from the real tarballs:

```text
8d99142afd92576f30b0cd7cb42a8dc6809998bc5d607d88761f512e26c7db20  hello-2.12.1.tar.gz
9a93b2b7dfdac77ceba5a558a580e74667dd6fede4585b91eefb60f03b72df23  zlib-1.3.1.tar.gz
```

Don't treat them as proof that SPK packaging works.

## Build

```bash
cd packages/core/zlib
spk build
```

That fails until Codex implements `spk build`. There's no fallback script that
pretends to make a package.

## Channels

New recipes go to `testing`. They move to `stable` after a real build and a
recorded check. Binary packages will go to GitHub Releases later. See
[CHANNELS.md](CHANNELS.md) and [docs/SPKBUILD.md](docs/SPKBUILD.md).

## Contributing

1. Put the recipe in the right category.
2. Pin every source with a real SHA-256 checksum.
3. Keep runtime and build deps separate.
4. Build it and check the file list before asking for promotion.
5. Send it to `testing` first.

No Fedora or other distro binaries go into the installed system.
