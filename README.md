# Silen packages

This repo contains the package recipes for Silen Linux.

To add a package yourself, use [the recipe guide](docs/SPKBUILD.md) and
[AGENTS.md](AGENTS.md) to choose a folder, check the upstream build
instructions and write an `SPKBUILD`. Open a pull request with the upstream
checksum and your test results. Label any steps you could only review.

You can also give this prompt to a coding agent.

```text
Read AGENTS.md and create a Silen Linux package for [PACKAGE NAME].
Use the official upstream source and verify its checksum. List runtime and
build dependencies separately. Follow the upstream build instructions.
If the independent Silen build environment is available, run spk build and
test the resulting package. Report which steps ran and what is pending.
```

Run `spk build` next to the recipe with rootless Podman and a verified Silen
build image set in `SPK_BUILD_IMAGE`. The official image is still pending.
GNU Hello has run on the independent live system.

Release archives are uploaded with `scripts/publish.sh`. It also writes the
signed repository index. Run `scripts/audit.sh` to compare every recipe with
the latest published index. See [the publishing
steps](docs/SPKBUILD.md#publishing) and [install and audit
usage](docs/SPKBUILD.md#installing-packages).
