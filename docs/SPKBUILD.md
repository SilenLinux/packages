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

These folders are categories, not release channels.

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
SPK resolves dependencies automatically from the rolling repository.

The live base includes ncurses without a package record. Until base packaging
covers it, recipes that need ncurses depend on `glibc` at runtime and list
`ncurses` in `makedepends`.

## Sources

```bash
source=("https://example.org/project-${version}.tar.gz")
sha256sums=("8d9914...")
```

- Every real recipe needs a checksum for every source.
- Get the archive from upstream and check the published checksum or signature
  where available.
- Use `local_source=src` for an adjacent local source directory.
- Signature checking is planned. For now a checksum only proves the archive
  matches what we recorded.
- Builds shouldn't need network access. Rust, Go and Neovim may need a
  preloaded cargo, Go module or bundled dependency cache in the official
  build image. If a cache is missing, the build must fail.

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
- `$builddir` is the working directory for build and package functions.
- `$pkgdir` is the staging root, like `$pkgdir/usr/...`.
- `package()` only writes below `$pkgdir`. It must not touch the host.
- Errors stop the build. Don't hide them.

## Examples

- `extra/hello/SPKBUILD`: GNU Hello
- `core/zlib/SPKBUILD`: zlib

Both checksums were checked by downloading the archives on 2026-12-10. The
recipes haven't been built in CI, and the files say they're examples.

## Publishing

Silen has one official rolling repository. There are no public testing or
stable channels.

1. Put the recipe in the right category.
2. Build it with `spk build` using the pinned independent Silen image.
   The image must already contain the recipe's build and runtime dependencies.
3. Check the file list, metadata and checksums.
4. Publish the binary package in GitHub Releases.
5. Regenerate the rolling repository index.

Put verified archives in `out/release`, then run:

```bash
scripts/publish.sh packages-YYYY.MM.DD KEY.pem SERIAL out/release
```

The script verifies every archive, creates the GitHub release and writes a
signed index. `INDEX_OUT` sets the output path. The index is not uploaded.
Publish it at the stable repository HTTPS URL.

The production signing key stays outside Git. The index format is in the SPK
repo (`SPEC.md`). It is plain text and must never be sourced or evaluated.
Don't upload placeholders, unsigned indexes or fake signatures.
