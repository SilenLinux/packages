# packages

SPKBUILD recipes for Silen Linux 2.0 “Event Horizon”.

> **Status: draft.** The recipe format is proposed and two example recipes
> exist. Nothing has been built in CI, `spk build` is not implemented, and no
> binary packages or repositories have been published.

## Layout

```text
packages/
├── core/       base system and libraries
├── extra/      additional userland packages
├── desktop/    COSMIC and desktop packages (empty)
├── docs/       SPKBUILD draft specification
├── CHANNELS.md stable/testing promotion policy
└── README.md
```

## Example recipes

| Recipe | Source checksum | Build status |
| --- | --- | --- |
| `extra/hello/SPKBUILD` | Verified 2026-12-10 | Not built in CI |
| `core/zlib/SPKBUILD` | Verified 2026-12-10 | Not built in CI |

Checksums were computed from the actual downloaded archives:

```text
8d99142afd92576f30b0cd7cb42a8dc6809998bc5d607d88761f512e26c7db20  hello-2.12.1.tar.gz
9a93b2b7dfdac77ceba5a558a580e74667dd6fede4585b91eefb60f03b72df23  zlib-1.3.1.tar.gz
```

The examples are labelled as unverified builds. Do not treat them as proof
that SPK packaging works.

## Building

```bash
cd packages/core/zlib
spk build
```

This fails until Codex implements `spk build`. There is no fallback script that
pretends to produce a package.

## Channels

- `testing`: new and updated recipes after local validation
- `stable`: recipes promoted from testing after recorded validation

Binary artifacts will eventually be published through GitHub Releases with
checksums. See [CHANNELS.md](CHANNELS.md) and
[docs/SPKBUILD.md](docs/SPKBUILD.md).

## Contributing

1. Add or update a recipe under the correct category.
2. Pin every source with a verified SHA-256 checksum.
3. Keep runtime and build dependencies separate.
4. Build and inspect the file list before proposing promotion.
5. Submit changes for the `testing` channel first.

No Fedora or other distribution binary packages may be used as recipe inputs
for the installed system.
