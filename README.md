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

Package archives are shared by main and testing. Upload each archive to a
package release once and keep its URL and contents immutable. Stage the signed
inventory with `scripts/publish-branch.sh stage`. After validation, publish it
with `scripts/publish-branch.sh promote`. Main retains the existing GitHub
latest-release URL. Testing uses the `index-testing` ref. Refresh testing
against main after promoting a new main inventory.

Run `scripts/audit.sh` to compare recipes with the published inventory.
