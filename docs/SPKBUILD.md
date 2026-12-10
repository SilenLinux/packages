# SPKBUILD — Draft 0

Status: **draft**. SPKBUILD is the Bash recipe format used to build `.spk`
packages for Silen Linux. It is heavily inspired by simple source-based recipe
formats but is not claimed to be compatible with any other distribution.

## Recipe layout

A recipe is a directory containing a file named `SPKBUILD`:

```text
packages/
├── core/       base system and libraries
├── extra/      additional userland packages
└── desktop/    COSMIC and desktop packages
```

## Metadata

```bash
name="hello"
version="2.12.1"
release=1
arch="x86_64"
description="GNU Hello example program"
license="GPL-3.0-or-later"
upstream_url="https://www.gnu.org/software/hello/"
```

| Variable | Meaning |
| --- | --- |
| `name` | Package name (lowercase) |
| `version` | Upstream version |
| `release` | Positive integer, incremented per rebuild |
| `arch` | `x86_64` |
| `description` | One-line summary |
| `license` | SPDX expression |
| `upstream_url` | Upstream project URL |

## Dependencies

```bash
depends=("glibc")                 # required at runtime
makedepends=("gcc" "make")        # required only to build
```

Dependencies are package names, not file paths. Version constraints are not
defined in this draft.

## Sources and integrity

```bash
source=("https://example.org/project-${version}.tar.gz")
sha256sums=("8d9914...")
```

- Every real recipe must carry a checksum for every source.
- Checksums are computed from the actual downloaded archive and recorded with
  a date; they are never invented.
- Signature verification is planned. Until then, a checksum only proves the
  archive matches what was recorded, not who produced it.
- No network access inside `build()` or `package()` should be required.

## Build and package functions

```bash
build() {
    cd "${srcdir}/project-${version}"
    ./configure --prefix=/usr
    make -j"${JOBS:-$(nproc)}"
}

package() {
    cd "${srcdir}/project-${version}"
    make DESTDIR="${pkgdir}" install
}
```

- `$srcdir` is the directory where sources are extracted.
- `$pkgdir` is the staging root for the package (`$pkgdir/usr/...`).
- `package()` must write only below `$pkgdir`; it must not modify the host.
- Failures must abort the build; a recipe must never mask errors.

## Example recipes

- `extra/hello/SPKBUILD` — GNU Hello
- `core/zlib/SPKBUILD` — zlib

Both checksums were verified by downloading the archives on 2026-12-10. The
recipes have **not** been built in CI and are labeled as unverified examples.
They are not claims of a working package pipeline.

## Channels and submission

1. Put a new recipe in the correct category on a branch.
2. Build it locally with `spk build` (pending implementation).
3. Verify the file list, metadata, and checksums.
4. Submit it for the `testing` channel.
5. Promote to `stable` only after validation is recorded.

Binary packages will eventually be published through GitHub Releases. Do not
upload placeholder binaries or generate fake repository signatures.
