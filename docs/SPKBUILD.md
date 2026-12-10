# SPKBUILD

Draft. SPKBUILD is the Bash recipe format for Silen `.spk` packages. It's
inspired by other simple source-based formats, but it isn't compatible with
them.

## Layout

A recipe is a folder with a file named `SPKBUILD`:

```text
packages/
├── core/       base system and libraries
├── extra/      extra userland packages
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

- `name`: lowercase package name
- `version`: upstream version
- `release`: integer, goes up on rebuilds
- `arch`: `x86_64`
- `description`: one line
- `license`: SPDX expression
- `upstream_url`: project URL

## Dependencies

```bash
depends=("glibc")                 # runtime
makedepends=("gcc" "make")        # build only
```

Deps are package names, not file paths. This draft has no version constraints.

## Sources

```bash
source=("https://example.org/project-${version}.tar.gz")
sha256sums=("8d9914...")
```

- Every real recipe needs a checksum for every source.
- Checksums come from the downloaded archive and get a date. Never make one up.
- Signature checking is planned. For now a checksum only proves the archive
  matches what we recorded.
- `build()` and `package()` shouldn't need network access.

## Build and package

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

- `$srcdir` is where sources are extracted.
- `$pkgdir` is the staging root, like `$pkgdir/usr/...`.
- `package()` only writes below `$pkgdir`. It must not touch the host.
- Errors stop the build. Don't hide them.

## Examples

- `extra/hello/SPKBUILD`: GNU Hello
- `core/zlib/SPKBUILD`: zlib

Both checksums were checked by downloading the archives on 2026-12-10. The
recipes haven't been built in CI, and the files say they're examples.

## Channels

1. Put the recipe in the right category on a branch.
2. Build it with `spk build` once that works.
3. Check the file list, metadata and checksums.
4. Send it to `testing`.
5. Move it to `stable` after validation.

Binary packages will go to GitHub Releases later. Don't upload placeholders or
make fake signatures.
