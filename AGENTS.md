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
See [GNU Hello](extra/hello/SPKBUILD) for a source-verified recipe. A
binary built with Silen's cross compiler has run in the live system.

Once the independent build environment is available, run `spk build`
from the recipe folder with `SPK_BUILD_IMAGE` pointing to its verified
digest. Official packages must use Silen's toolchain and libraries. Check the archive with `spk verify` and install, run and remove
it in a disposable Silen root. Record the source verification and test results. Mark untested steps clearly.

## Local-source example

Create `src/hello` with these two lines.

```sh
#!/bin/sh
echo hello
```

```bash
name=hello
version=1.0
release=1
arch=x86_64
description="Shell recipe test"
license=MIT
local_source=src

build() {
    test "$(id -u)" -ne 0
    cp "$srcdir/hello" "$builddir/hello"
}

package() {
    install -Dm755 "$builddir/hello" "$pkgdir/usr/bin/hello"
}
```

SPK's rootless integration test builds and installs this example. It uses
a shell script and does not compile against the test image's libraries.
It is separate from the GNU Hello recipe.

## Git workflow

- Check Git status and fetch the target branch before committing. Review
  incoming changes before pushing. Preserve unrelated work.
- Commit completed, tested changes with a short message and push directly
  to the existing branch used for the work. Routine pushes need no separate
  confirmation, pull request or new branch.
- External contributors can submit pull requests.
- Force-push only with explicit instructions from the repository owner.
- Keep handoffs, internal reports, generated artifacts and credentials out
  of Git.
