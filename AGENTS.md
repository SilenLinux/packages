# Packaging for Silen

Use `core/` for the kernel, toolchain and basic runtime, `extra/` for
optional user packages, and `desktop/` for the graphical stack. These
folders share one rolling repository.

Put a Bash file named `SPKBUILD` in the package folder. Set `name`,
`version`, `release`, `arch`, `description`, `license` and
`upstream_url`. Use `arch=x86_64` and increase `release` for rebuilds of
the same upstream version. List runtime packages in `depends` and
build-only packages in `makedepends`.

Use verified official upstream URLs in `source` and matching SHA-256
values in `sha256sums`. Check the release and build instructions upstream.
Never invent versions, URLs, checksums or dependencies.

The builder will unpack sources into `srcdir` and provide `builddir` for
build output. Set `local_source=src` to use an adjacent source directory.
`build()` compiles the software and `package()` installs
into `pkgdir`, normally with `DESTDIR="$pkgdir"` and prefix `/usr`.
See [GNU Hello](extra/hello/SPKBUILD) for a source-verified recipe. Its
independent build is still pending.

Once the independent build environment is available, run `spk build`
from the recipe folder with `SPK_BUILD_IMAGE` pointing to its verified
digest. Official packages must use Silen's toolchain and libraries. Check the archive with `spk verify` and install, run and remove
it in a disposable Silen root. Submit the recipe in a pull request with
the source verification and test results. Mark untested steps clearly.
