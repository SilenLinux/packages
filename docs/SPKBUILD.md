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

Runtime dependencies belong in `depends` even when the live base does not
yet have an SPK record for them. Do not drop a real dependency to make an
install succeed. The package builder also records `makedepends` as
`build_depends` in archive metadata for information; the index and SPK
dependency resolution use only `depends`.

The live base still lacks SPK ownership records for several packages that
are installed outside SPK, including `systemd`, `dbus`, `glib` and
`openssl`. Packages that depend on them can fail dependency resolution on a
fresh live root until the base ownership migration is complete.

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

## Installing packages

Clients read the rolling index from
[the latest signed index](https://github.com/SilenLinux/packages/releases/latest/download/index.signed).
Configure the URL and public key in `/etc/spk/repository.toml`, then sync and
install:

```bash
spk sync
spk ls -a
spk search NAME
spk info NAME
spk get NAME
```

`spk get ./FILE.spk` installs a local archive. `spk --root /path/to/silen get
NAME` installs into a disposable target root. A package is not considered
covered until its archive is in the signed index; installation can still be
blocked by missing base ownership records.

## Auditing coverage

Compare every recipe with the signed index:

```bash
scripts/audit.sh
scripts/audit.sh /path/to/index.signed
```

The script downloads the latest index, verifies its Ed25519 signature with the
production public key, and reports recipes that are missing or whose version
or release differs from the index. Override `INDEX_URL` or `PUBLIC_KEY` for a
different repository. It exits nonzero when coverage is incomplete.

As of 2026-12-12, the signed index covers all 59 recipes and all published
archives pass `spk verify`. Known installation limitations include: missing
base ownership records, conflicts with the combined `silen-live-audio` base
package, and the LLVM runtime required by `mesa-build-tools`.

## Publishing

Use one rolling index. Only an index release should be marked latest.

Build and test each new archive in a disposable Silen root. Check the
manifest, runtime dependencies and checksums. Increase the release number
when changing a package without changing its upstream version. Put only
new archives in `out/release` and choose a new date tag and a serial higher
than the latest `index-N` release.

```bash
scripts/publish.sh packages-YYYY.MM.DD ~/.local/share/spk-signing/repository.pem SERIAL out/release
```

Run one publisher at a time. It verifies the archives, downloads the
previous signed index and uploads binaries to a dated GitHub release.
SPK verifies the prior signature, retains unchanged records and checks
the HTTPS downloads before signing. The script publishes `index-N` and
compares its bytes with the public endpoint. If publication stops, check
the latest release before retrying. Never overwrite an asset or reuse
a serial. Keep older releases available. Never source the index.

Keep the Ed25519 PEM file outside Git and all builds in an owner-only
directory (0700), with mode 0600. Store a separate encrypted offline
backup with restricted access. Test recovery in a private directory by
comparing the restored public key with Silen's `config/repository.toml`.

```bash
openssl pkey -in repository.pem -pubout -outform DER | tail -c 32 | od -An -tx1 | tr -d ' \n'
```

On loss, restore the backup and verify the last published index before
signing again. On compromise, stop publishing and distribute a replacement
public key through an independently authenticated system update. A new
signature alone cannot establish trust in a replacement key.
