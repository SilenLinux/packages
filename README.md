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

`spk build` and the official build image are still in development.
